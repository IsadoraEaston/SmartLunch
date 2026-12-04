# Modèle de données — SmartLunch

Modèle Entity Framework Core Code First, 12 tables. Les clés primaires sont marquées `PK`, les clés étrangères `FK`.

## Aperçu du fil principal (5 entités)

Schéma simplifié du parcours Parent → Enfant → Commande → Repas, avec le remboursement en crédit qui revient au parent. Les tables d'association et les champs détaillés figurent dans le schéma complet ci-dessous.

```mermaid
erDiagram
    ApplicationUser ||--o{ Child : "ParentId"
    ApplicationUser ||--o{ CreditTransaction : "ParentId"
    Child ||--o{ Order : "ChildId"
    Meal ||--o{ Order : "MealId"
    Order ||--o{ CreditTransaction : "OrderId (facultatif)"

    ApplicationUser {
        string Id PK
        string FirstName
        string LastName
        decimal CreditBalance
    }
    Child {
        int Id PK
        string FirstName
        string ClassNumber
        int Status
        string ParentId FK
    }
    Order {
        int Id PK
        int ChildId FK
        int MealId FK
        date Date
        decimal TotalPrice
        int Status
    }
    Meal {
        int Id PK
        string Name
        decimal Price
        bool IsActive
    }
    CreditTransaction {
        int Id PK
        string ParentId FK
        int OrderId FK
        decimal Amount
        int Type
        string Reason
    }
```

## Schéma complet (12 tables)

```mermaid
erDiagram
    ApplicationUser ||--o{ Child : "ParentId"
    ApplicationUser ||--o{ CreditTransaction : "ParentId"
    ApplicationUser ||--o{ ContactMessage : "ParentId"
    Child ||--o{ Order : "ChildId"
    Meal ||--o{ Order : "MealId"
    Child ||--o{ ChildAllergy : "ChildId"
    Allergy ||--o{ ChildAllergy : "AllergyId"
    Meal ||--o{ MealAllergy : "MealId"
    Allergy ||--o{ MealAllergy : "AllergyId"
    DailyMenu ||--o{ DailyMenuMeal : "DailyMenuId"
    Meal ||--o{ DailyMenuMeal : "MealId"
    Child ||--o{ FavoriteMeal : "ChildId"
    Meal ||--o{ FavoriteMeal : "MealId"
    Child ||--o{ ContactMessage : "ChildId"
    Order ||--o{ CreditTransaction : "OrderId (facultatif)"

    ApplicationUser {
        string Id PK
        string FirstName
        string LastName
        decimal CreditBalance
    }
    Child {
        int Id PK
        string FirstName
        string LastName
        string ClassNumber
        string FoodPreferences
        int Status
        string RejectionReason
        string ParentId FK
    }
    Meal {
        int Id PK
        string Name
        string Description
        decimal Price
        bool IsVegetarian
        bool IsActive
    }
    DailyMenu {
        int Id PK
        date Date
        bool IsClosed
        string ClosedReason
    }
    DailyMenuMeal {
        int DailyMenuId FK
        int MealId FK
    }
    Order {
        int Id PK
        int ChildId FK
        int MealId FK
        date Date
        bool HasExtraPortion
        decimal UnitPrice
        decimal ExtraFee
        decimal TotalPrice
        int Status
        datetime CreatedAt
        datetime CancelledAt
    }
    Allergy {
        int Id PK
        string Name
    }
    ChildAllergy {
        int ChildId FK
        int AllergyId FK
    }
    MealAllergy {
        int MealId FK
        int AllergyId FK
    }
    FavoriteMeal {
        int ChildId FK
        int MealId FK
    }
    CreditTransaction {
        int Id PK
        string ParentId FK
        int OrderId FK
        decimal Amount
        int Type
        datetime Date
        string Reason
    }
    ContactMessage {
        int Id PK
        string ParentId FK
        int ChildId FK
        string Message
        datetime SentAt
        bool IsRead
    }
```

## Contraintes portées par la base (`ApplicationDbContext`)

- `DailyMenu.Date` : index unique — un seul menu par date.
- `Allergy.Name` : index unique.
- `Order (ChildId, Date)` : index unique filtré `[Status] = 0` — une seule commande active par enfant et par jour.
- `CreditTransaction.OrderId` : index unique filtré `OrderId IS NOT NULL AND Type IN (0, 1)` — un seul remboursement par commande.
- `Order.MealId` : `DeleteBehavior.Restrict` — un repas déjà commandé est désactivé au lieu d'être supprimé.
- Tables d'association : clés composées (`DailyMenuMeal`, `ChildAllergy`, `MealAllergy`, `FavoriteMeal`).

## Choix de conception

- Les prix sont **copiés** dans `Order` au moment de la commande (`UnitPrice`, `ExtraFee`, `TotalPrice`) : si l'administrateur change un prix plus tard, les anciennes commandes et les remboursements restent exacts.
- Une commande annulée garde son historique (`Status = Cancelled`) : pas de suppression, donc pas de double remboursement.
- `Allergy` est une table gérée par l'admin ; `OrderStatus` et `ChildStatus` sont des enums du code.
