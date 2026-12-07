namespace SmartLunch.Models
{
    // Page « Mes crédits » : solde actuel du parent + historique de ses transactions.
    public class CreditViewModel
    {
        // Solde disponible (crédits restants)
        public decimal Balance { get; set; }

        // Transactions du parent, les plus récentes d'abord (géré par le service)
        public List<CreditTransaction> Transactions { get; set; } = new();
    }
}
