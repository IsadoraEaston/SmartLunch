using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SmartLunch.Data;
using SmartLunch.Models;

namespace SmartLunch.Controllers.Admin
{
    // Boîte de réception des messages des parents (côté Administrateur)
    [Authorize(Roles = IdentitySeeder.AdministratorRole)]
    [Route("Admin/Messages")]
    public class ContactMessagesController : Controller
    {
        private readonly ApplicationDbContext _db;

        public ContactMessagesController(ApplicationDbContext db)
        {
            _db = db;
        }

        // GET: Admin/Messages — tous les messages, les plus récents d'abord
        [HttpGet("")]
        public async Task<IActionResult> Index()
        {
            var messages = await _db.ContactMessages
                .Include(m => m.Parent)
                .Include(m => m.Child)
                .OrderByDescending(m => m.SentAt)
                .ToListAsync();

            return View("~/Views/Admin/ContactMessages/Index.cshtml", messages);
        }

        // POST: Admin/Messages/MarkRead/5 — marque le message comme lu
        [HttpPost("MarkRead/{id:int}")]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> MarkRead(int id)
        {
            var message = await _db.ContactMessages.FirstOrDefaultAsync(m => m.Id == id);
            if (message == null) return NotFound();

            // Idempotent : déjà lu, on ne resauvegarde pas
            if (!message.IsRead)
            {
                message.IsRead = true;
                await _db.SaveChangesAsync();
                TempData["Success"] = "Message marqué comme lu.";
            }

            return RedirectToAction(nameof(Index));
        }
    }
}
