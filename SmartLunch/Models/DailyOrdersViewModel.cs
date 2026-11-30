namespace SmartLunch.Models
{
    // Ce que la page « Commandes du jour » affiche (section 3.2)
    public class DailyOrdersViewModel
    {
        // La date choisie par l'administrateur
        public DateOnly Date { get; set; }

        // La journée est-elle fermée ? (raison affichée si oui)
        public bool IsClosed { get; set; }
        public string? ClosedReason { get; set; }

        // Une ligne par commande active : Nom, Prénom, Classe, Repas, Portion supplémentaire
        public List<DailyOrderRow> Orders { get; set; } = new();

        // Le nombre de commandes par repas, pour la préparation de la cantine
        public List<MealOrderCount> MealCounts { get; set; } = new();

        public int TotalOrders => Orders.Count;
    }

    public class DailyOrderRow
    {
        public string LastName { get; set; } = string.Empty;
        public string FirstName { get; set; } = string.Empty;
        public string ClassNumber { get; set; } = string.Empty;
        public string MealName { get; set; } = string.Empty;
        public bool HasExtraPortion { get; set; }

        // Allergies de l'enfant : utile pour la cuisine
        public string Allergies { get; set; } = string.Empty;
        public string? FoodPreferences { get; set; }
    }

    public class MealOrderCount
    {
        public string MealName { get; set; } = string.Empty;
        public int Count { get; set; }
        public int ExtraPortions { get; set; }
    }
}