using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SmartLunch.Data;
using SmartLunch.Models;

namespace SmartLunch.Controllers.Admin
{
    [Authorize(Roles = IdentitySeeder.AdministratorRole)]
    [Route("Admin/Orders")]
    public class OrdersController : Controller
    {
        private readonly ApplicationDbContext _db;

        public OrdersController(ApplicationDbContext db)
        {
            _db = db;
        }

        // GET: Admin/Orders?date=2026-11-26
        // Sans date : aujourd'hui. Lecture seule, donc AsNoTracking.
        [HttpGet("")]
        public async Task<IActionResult> Index(DateOnly? date)
        {
            var day = date ?? DateOnly.FromDateTime(DateTime.Now);

            var menu = await _db.DailyMenus
                .AsNoTracking()
                .FirstOrDefaultAsync(d => d.Date == day);

            // Seulement les commandes actives de cette journée
            var orders = await _db.Orders
                .AsNoTracking()
                .Where(o => o.Date == day && o.Status == OrderStatus.Active)
                .Include(o => o.Meal)
                .Include(o => o.Child).ThenInclude(c => c!.ChildAllergies).ThenInclude(ca => ca.Allergy)
                .OrderBy(o => o.Child!.LastName)
                .ThenBy(o => o.Child!.FirstName)
                .ToListAsync();

            var vm = new DailyOrdersViewModel
            {
                Date = day,
                IsClosed = menu?.IsClosed ?? false,
                ClosedReason = menu?.ClosedReason,
                Orders = orders.Select(o => new DailyOrderRow
                {
                    LastName = o.Child!.LastName,
                    FirstName = o.Child.FirstName,
                    ClassNumber = o.Child.ClassNumber,
                    MealName = o.Meal!.Name,
                    HasExtraPortion = o.HasExtraPortion,
                    Allergies = string.Join(", ", o.Child.ChildAllergies.Select(ca => ca.Allergy!.Name)),
                    FoodPreferences = o.Child.FoodPreferences
                }).ToList(),
                // Totaux par repas, pour la préparation de la cantine
                MealCounts = orders
                    .GroupBy(o => o.Meal!.Name)
                    .Select(g => new MealOrderCount
                    {
                        MealName = g.Key,
                        Count = g.Count(),
                        ExtraPortions = g.Count(o => o.HasExtraPortion)
                    })
                    .OrderBy(m => m.MealName)
                    .ToList()
            };

            return View("~/Views/Admin/Orders/Index.cshtml", vm);
        }
    }
}