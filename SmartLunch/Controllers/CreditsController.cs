using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using SmartLunch.Data;
using SmartLunch.Models;
using SmartLunch.Services;

namespace SmartLunch.Controllers
{
    [Authorize(Roles = IdentitySeeder.ParentRole)]
    public class CreditsController : Controller
    {
        private readonly ICreditService _credit;
        private readonly UserManager<ApplicationUser> _userManager;

        public CreditsController(ICreditService credit, UserManager<ApplicationUser> userManager)
        {
            _credit = credit;
            _userManager = userManager;
        }

        // GET: /Credits — solde et historique du parent connecté (lecture seule)
        public async Task<IActionResult> Index()
        {
            // Le parent vient de l'identité connectée : jamais d'Id reçu du formulaire ou de l'URL
            var parentId = _userManager.GetUserId(User)!;

            var balance = await _credit.GetBalanceAsync(parentId);
            var transactions = await _credit.GetTransactionsAsync(parentId);

            var vm = new CreditViewModel
            {
                Balance = balance,
                Transactions = transactions
            };

            return View(vm);
        }
    }
}
