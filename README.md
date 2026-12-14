# SmartLunch

Application de commande de repas scolaire.
School lunch ordering application.

Projet de session du cours 420-DW4-AS au Collège LaSalle. Réalisé en ASP.NET Core MVC (.NET 9), Entity Framework Core, ASP.NET Identity et SQL Server LocalDB.

---

## Français

### Prérequis

- .NET SDK 9.0
- SQL Server LocalDB
- Outil en ligne de commande `dotnet-ef` (terminal uniquement) : `dotnet tool install --global dotnet-ef`

### Installation et lancement

**Visual Studio**

1. Cloner le dépôt.
2. Ouvrir `SmartLunch.slnx`.
3. Appliquer les migrations (`Update-Database` dans la Console du gestionnaire de packages), puis lancer avec F5.

**Ligne de commande**

1. Cloner le dépôt.
2. Appliquer les migrations : `dotnet ef database update --project SmartLunch`.
3. Lancer l'application : `dotnet run --project SmartLunch --launch-profile http`.

Adresse : <https://localhost:7129> (Visual Studio) ou <http://localhost:5065> (ligne de commande)

Les rôles, les comptes de test et les données de démonstration (allergies, repas, menus) sont créés automatiquement au démarrage en environnement de développement. Les menus de démonstration couvrent les jours de semaine du 16 novembre au 18 décembre 2026 ; deux journées pédagogiques y sont fermées (20 novembre et 4 décembre).

Pour remettre la base de démonstration à zéro, exécuter `scripts/reset-demo.sql`, puis relancer l'application une fois. Les enfants de démo sont à réinscrire et à approuver.

### Comptes de test

| Rôle | Courriel | Mot de passe |
|------|-----------|--------------|
| Administrateur | admin@smartlunch.test | `Test123!` |
| Parent | parent1@smartlunch.test | `Test123!` |
| Parent | parent2@smartlunch.test | `Test123!` |

### Fonctionnalités

**Administrateur**

- Gestion des repas (prix, allergènes, actif/inactif)
- Planification des menus (3 repas par journée ouverte)
- Approbation ou rejet des inscriptions d'enfants ; en cas de rejet, les commandes encore modifiables sont annulées et remboursées en crédit au parent
- Commandes du jour : liste des commandes actives et totaux par repas (lecture seule)
- Fermeture exceptionnelle d'une journée, avec remboursement des commandes en crédit
- Boîte de réception des messages des parents, avec statut « Lu / Non lu »

**Parent**

- Fiche des enfants, allergies et préférences alimentaires
- Calendrier mensuel des repas (repas populaire, favoris ajoutés / retirés en un clic)
- Commande, modification et annulation jusqu'à 8 h 30 le jour même
- Suivi du solde et historique des crédits
- Formulaire de contact

### Règles appliquées

- Délai : les jours futurs sont libres ; le jour même, la commande, la modification et l'annulation sont possibles jusqu'à 8 h 30 ; une journée passée est fermée à toute opération.
- Une seule commande active par enfant et par jour.
- Aucune commande un jour fermé, un repas inactif ou un repas absent du menu.
- Prix, frais de portion supplémentaire et crédits sont calculés côté serveur : le formulaire n'envoie que des identifiants, le prix est relu en base.
- Un parent ne voit que ses propres enfants.
- Les allergènes des repas sont affichés ; un avertissement signale ceux qui correspondent à une allergie de l'enfant.
- Si les allergies d'un enfant sont modifiées, son inscription revient en attente d'approbation.
- Un enfant doit être approuvé pour commander.
- Portion supplémentaire : 0,75 $.
- Une annulation avant la limite est remboursée en crédit ; un seul remboursement par commande.
- Fermeture exceptionnelle : toutes les commandes du jour sont annulées et remboursées en crédit.

### Structure du projet

- `SmartLunch/Controllers` : contrôleurs administratifs et parentaux
- `SmartLunch/Models` : entités, viewmodels et énumérations
- `SmartLunch/Services` : logique de commande et de crédit
- `SmartLunch/Data` : contexte EF Core, seeders et migrations
- `SmartLunch/Views` : vues Razor
- `SmartLunch/Areas/Identity` : pages Identity

### Documentation

- [Rapport](docs/rapport.md)
- [Diagramme de la base de données](docs/er-diagram.md)
- [Architecture](docs/architecture.md)
- [Flux commande et crédit](docs/order-credit-flow.md)
  
### Équipe

- Isabelle — @IsadoraEaston : côté Parent, entités et contexte de données
- Xuefeng — @NexPathArchitect : côté Administrateur, services de commande et de crédit

---

## English

### Requirements

- .NET SDK 9.0
- SQL Server LocalDB
- `dotnet-ef` command-line tool (terminal only): `dotnet tool install --global dotnet-ef`

### Installation and run

**Visual Studio**

1. Clone the repository.
2. Open `SmartLunch.slnx`.
3. Apply the migrations (`Update-Database` in the Package Manager Console), then press F5.

**Command line**

1. Clone the repository.
2. Apply the migrations: `dotnet ef database update --project SmartLunch`.
3. Run the application: `dotnet run --project SmartLunch --launch-profile http`.

Address: <https://localhost:7129> (Visual Studio) or <http://localhost:5065> (command line)

Roles, test accounts and demo data (allergies, meals, menus) are created automatically on startup in development. The demo menus cover weekdays from November 16 to December 18, 2026; two professional development days are closed (November 20 and December 4).

To reset the demo database, run `scripts/reset-demo.sql`, then start the application once. Demo children must be registered and approved again.

### Test accounts

| Role | Email | Password |
|------|-------|----------|
| Administrator | admin@smartlunch.test | `Test123!` |
| Parent | parent1@smartlunch.test | `Test123!` |
| Parent | parent2@smartlunch.test | `Test123!` |

### Features

**Administrator**

- Meal management (price, allergens, active/inactive)
- Menu planning (3 meals per open day)
- Approve or reject child registrations; on rejection, still-editable orders are cancelled and refunded as credit to the parent
- Daily orders: active orders and totals per meal (read-only)
- Exceptional day closure, with orders refunded as credit
- Parent message inbox, with "Read / Unread" status

**Parent**

- Child profile, allergies and food preferences
- Monthly meal calendar (popular meals, favorites added / removed with one click)
- Order, modification and cancellation until 8:30 AM on the meal day
- Credit balance and transaction history
- Contact form

### Business rules

- Cutoff: future days are free; on the meal day, ordering, modification and cancellation are allowed until 8:30 AM; a past day is closed to any operation.
- One active order per child per day.
- No order on a closed day, for an inactive meal, or for a meal missing from the menu.
- Prices, extra portion fee and credits are calculated server-side: the form sends identifiers only, the price is read back from the database.
- A parent sees only their own children.
- Meal allergens are displayed; a warning flags those matching a child's allergy.
- When a child's allergies are changed, their registration goes back to pending approval.
- A child must be approved before ordering.
- Extra portion: $0.75.
- A cancellation before the cutoff is refunded as credit; one refund per order.
- Exceptional closure: all orders for the day are cancelled and refunded as credit.

### Project structure

- `SmartLunch/Controllers`: admin and parent controllers
- `SmartLunch/Models`: entities, viewmodels and enums
- `SmartLunch/Services`: order and credit logic
- `SmartLunch/Data`: EF Core context, seeders and migrations
- `SmartLunch/Views`: Razor views
- `SmartLunch/Areas/Identity`: Identity pages

### Documentation

- [Report (French)](docs/rapport.md)
- [Database diagram](docs/er-diagram.md)
- [Architecture](docs/architecture.md)
- [Order and credit flow](docs/order-credit-flow.md)
  
### Team

- Isabelle — @IsadoraEaston: parent side, entities and data context
- Xuefeng — @NexPathArchitect: administrator side, order and credit services

---

### Configuration

Les paramètres se trouvent dans `SmartLunch/appsettings.json` : frais de portion supplémentaire, heure limite de commande, chaîne de connexion LocalDB.

Settings are in `SmartLunch/appsettings.json`: extra portion fee, order cutoff time, LocalDB connection string.
