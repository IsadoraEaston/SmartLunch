using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SmartLunch.Data;
using SmartLunch.Models;
using SmartLunch.Services;

namespace SmartLunch.Controllers.Admin
{
    // Approbation des inscriptions d'enfants (règle de l'enseignante)
    [Authorize(Roles = IdentitySeeder.AdministratorRole)]
    [Route("Admin/Inscriptions")]
    public class ChildApprovalsController : Controller
    {
        private readonly ApplicationDbContext _db;
        private readonly ICreditService _credit;
        private readonly IOrderService _orders;

        public ChildApprovalsController(ApplicationDbContext db, ICreditService credit, IOrderService orders)
        {
            _db = db;
            _credit = credit;
            _orders = orders;
        }

        // GET: Admin/Inscriptions — les inscriptions en attente d'abord
        [HttpGet("")]
        public async Task<IActionResult> Index()
        {
            var children = await _db.Children
                .Include(c => c.Parent)
                .Include(c => c.ChildAllergies).ThenInclude(ca => ca.Allergy)
                .OrderBy(c => c.Status)              // Pending (0) avant Approved (1) et Rejected (2)
                .ThenBy(c => c.LastName)
                .ThenBy(c => c.FirstName)
                .ToListAsync();

            return View("~/Views/Admin/ChildApprovals/Index.cshtml", children);
        }

        // POST: Admin/Inscriptions/Approve/5
        [HttpPost("Approve/{id:int}")]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Approve(int id)
        {
            var child = await _db.Children.FirstOrDefaultAsync(c => c.Id == id);
            if (child == null) return NotFound();

            child.Status = ChildStatus.Approved;
            child.RejectionReason = null;
            await _db.SaveChangesAsync();

            TempData["Success"] = $"L'inscription de {child.FirstName} {child.LastName} a été approuvée.";
            return RedirectToAction(nameof(Index));
        }

        // POST: Admin/Inscriptions/Reject/5 — la raison est obligatoire (affichée au parent)
        [HttpPost("Reject/{id:int}")]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Reject(int id, string? reason)
        {
            var child = await _db.Children.FirstOrDefaultAsync(c => c.Id == id);
            if (child == null) return NotFound();

            reason = reason?.Trim();
            if (string.IsNullOrEmpty(reason))
            {
                TempData["Error"] = $"Indiquez la raison du rejet pour {child.FirstName}.";
                return RedirectToAction(nameof(Index));
            }

            child.Status = ChildStatus.Rejected;
            child.RejectionReason = reason.Length <= 200 ? reason : reason.Substring(0, 200);
            // Rejet + remboursements dans une seule transaction : tout ou rien
            await using var tx = await _db.Database.BeginTransactionAsync();
            await _db.SaveChangesAsync();

            // Les commandes actives encore modifiables (même règle de 8 h 30 que le calendrier).
            // Choix voulu : les commandes passées, ou d'aujourd'hui après 8 h 30, restent actives
            // car le repas est déjà servi ou en préparation (même règle que l'annulation par le parent).
            var today = DateOnly.FromDateTime(DateTime.Now);
            var orderIds = (await _db.Orders
                    .Where(o => o.ChildId == child.Id && o.Status == OrderStatus.Active && o.Date >= today)
                    .Select(o => new { o.Id, o.Date })
                    .ToListAsync())
                .Where(o => _orders.CanStillChange(o.Date))
                .Select(o => o.Id)
                .ToList();

            // Chaque commande est annulée et remboursée en crédit au parent.
            // Tout ou rien : si un seul remboursement échoue, on sort sans CommitAsync,
            // et la transaction est annulée (rejet compris).
            var count = 0;
            var total = 0m;
            foreach (var orderId in orderIds)
            {
                var result = await _credit.RefundOrderAsync(
                    orderId, CreditTransactionType.Refund, $"Inscription de {child.FirstName} rejetée");
                if (!result.Success)
                {
                    TempData["Error"] = $"Le rejet de {child.FirstName} a été annulé : {result.Error}";
                    return RedirectToAction(nameof(Index));
                }
                count++;
                total += result.CreditedAmount ?? 0m;
            }

            await tx.CommitAsync();

            TempData["Success"] = count == 0
                ? $"L'inscription de {child.FirstName} {child.LastName} a été rejetée."
                : $"L'inscription de {child.FirstName} {child.LastName} a été rejetée. {count} commande(s) annulée(s) et {total:C} remboursés en crédit au parent.";
            return RedirectToAction(nameof(Index));
        }
    }
}
