# Architecture — ASP.NET Core MVC

```mermaid
flowchart TB
    subgraph Nav["Navigateur"]
        B[Pages Razor + _Layout selon le rôle]
    end

    subgraph Ctrl["Controllers"]
        direction LR
        PC["Côté Parent<br/>Children · Calendar · Contact"]
        AC["Côté Admin<br/>Meals · DailyMenus · Orders · ChildApprovals"]
        HM["Home · Areas/Identity (connexion)"]
    end

    subgraph Svc["Services (logique métier)"]
        OS["OrderService<br/>règle 8 h 30 · prix serveur"]
        CS["CreditService<br/>remboursement sans doublon"]
    end

    subgraph Data["Accès données"]
        DB["ApplicationDbContext (EF Core)"]
        SQL[("SQL Server LocalDB")]
    end

    Models["Models : entités + ViewModels"]

    B --> PC
    B --> AC
    B --> HM
    PC --> OS
    AC --> OS
    AC --> CS
    OS --> DB
    CS --> DB
    DB --> SQL
    Models -.-> Ctrl
    Models -.-> Svc
```

## Dossier par dossier

| Dossier | Rôle | Éléments principaux |
|---|---|---|
| `Models` | Entités de la base, viewmodels, énumérations | Child, Meal, DailyMenu, Order, FavoriteMeal, Allergy, ChildAllergy, MealAllergy, CreditTransaction, ContactMessage, ApplicationUser |
| `Controllers` | Écrans Parent | `ChildrenController`, `CalendarController`, `ContactController` |
| `Controllers/Admin` | Écrans administrateur | `MealsController`, `DailyMenusController`, `OrdersController`, `ChildApprovalsController` |
| `Services` | Logique métier hors contrôleurs | `OrderService`, `CreditService`, `OrderResult` |
| `Data` | Accès EF Core et données de départ | `ApplicationDbContext`, `IdentitySeeder`, `DbSeeder`, `Migrations/` |
| `Views` | Pages Razor, une par contrôleur | Vues Parent et Admin, `Shared/_Layout.cshtml` (menu selon le rôle) |
| `Areas/Identity` | Pages de connexion fournies par Identity | Login, inscription |

## Principe

Les contrôleurs reçoivent la requête, appellent les services ou le contexte, puis renvoient une vue. Les règles métier — prix, délais, crédits — sont dans les services, pas dans les vues.

- Contrôleurs Admin : `[Authorize(Roles = Administrator)]` + route `Admin/...`.
- Contrôleurs Parent : `[Authorize(Roles = Parent)]`.
- Lecture seule : les requêtes d'affichage utilisent `AsNoTracking`.
