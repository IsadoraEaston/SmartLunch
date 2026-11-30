# SmartLunch

Application de commande de repas scolaire.
School lunch ordering application.

Projet de session du cours 420-DW4-AS au Collège LaSalle. Réalisé en ASP.NET Core MVC (.NET 9), Entity Framework Core, ASP.NET Identity et SQL Server LocalDB.

---

## Français

### Prérequis

- .NET SDK 9.0
- SQL Server LocalDB

### Lancer le projet

1. Cloner le dépôt.
2. Appliquer les migrations : `Update-Database` dans la Console du gestionnaire de packages, ou `dotnet ef database update --project SmartLunch`.
3. Lancer l'application : `dotnet run --project SmartLunch --launch-profile http`.

Adresse par défaut : <http://localhost:5065>

Les rôles, les comptes de test et les données de démonstration (allergies, repas, menus) sont créés automatiquement au démarrage en environnement de développement.

### Comptes de test

| Rôle | Courriel | Mot de passe |
|------|-----------|--------------|
| Administrateur | admin@smartlunch.test | `Test123!` |
| Parent | parent1@smartlunch.test | `Test123!` |
| Parent | parent2@smartlunch.test | `Test123!` |

### Fonctionnalités

**Administrateur**

- Gestion des repas (prix, allergènes, actif/inactif)
- Planification des menus
- Approbation des inscriptions d'enfants

**Parent**

- Fiche des enfants, allergies et préférences alimentaires
- Calendrier mensuel des repas
- Formulaire de contact

### Règles appliquées

- Commande avant 8 h 30 le jour du repas.
- Portion supplémentaire : 0,75 $.
- Un enfant doit être approuvé pour commander.
- Annulation avant 8 h 30 : remboursement en crédit.
- Fermeture exceptionnelle : toutes les commandes du jour sont annulées et remboursées en crédit.
- Un seul remboursement par commande.

### Structure du projet

- `SmartLunch/Controllers` : contrôleurs administratifs et parentaux
- `SmartLunch/Models` : entités, viewmodels et énumérations
- `SmartLunch/Services` : logique de commande et de crédit
- `SmartLunch/Data` : contexte EF Core, seeders et migrations
- `SmartLunch/Views` : vues Razor
- `SmartLunch/Areas/Identity` : pages Identity

---

## English

### Requirements

- .NET SDK 9.0
- SQL Server LocalDB

### Run the project

1. Clone the repository.
2. Apply the migrations: `Update-Database` in the Package Manager Console, or `dotnet ef database update --project SmartLunch`.
3. Run the application: `dotnet run --project SmartLunch --launch-profile http`.

Default address: <http://localhost:5065>

Roles, test accounts and demo data (allergies, meals, menus) are created automatically on startup in development.

### Test accounts

| Role | Email | Password |
|------|-------|----------|
| Administrator | admin@smartlunch.test | `Test123!` |
| Parent | parent1@smartlunch.test | `Test123!` |
| Parent | parent2@smartlunch.test | `Test123!` |

### Features

**Administrator**

- Meal management (price, allergens, active/inactive)
- Menu planning
- Child registration approval

**Parent**

- Child profile, allergies and food preferences
- Monthly meal calendar
- Contact form

### Business rules

- Order before 8:30 AM on the meal day.
- Extra portion: $0.75.
- A child must be approved before ordering.
- Cancellation before 8:30 AM: refunded as credit.
- Exceptional closure: all orders for the day are cancelled and refunded as credit.
- One refund per order.

### Project structure

- `SmartLunch/Controllers`: admin and parent controllers
- `SmartLunch/Models`: entities, viewmodels and enums
- `SmartLunch/Services`: order and credit logic
- `SmartLunch/Data`: EF Core context, seeders and migrations
- `SmartLunch/Views`: Razor views
- `SmartLunch/Areas/Identity`: Identity pages

---

### Configuration

Les paramètres se trouvent dans `SmartLunch/appsettings.json` : frais de portion supplémentaire, heure limite de commande, chaîne de connexion LocalDB.

Settings are in `SmartLunch/appsettings.json`: extra portion fee, order cutoff time, LocalDB connection string.
