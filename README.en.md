# SmartLunch — Documentation (English)

[Français](README.fr.md) · [English](README.en.md)

**SmartLunch** is a school lunch ordering web application. Parents register their children and order from a monthly calendar; the administrator manages meals and menus, reviews registrations, follows the day's orders, and closes exceptional days with refunds.

**SmartLunch** est une application web de commande de repas scolaire. Les parents inscrivent leurs enfants et commandent à partir d'un calendrier mensuel ; l'administrateur gère les repas et les menus, approuve les inscriptions, suit les commandes du jour et ferme les journées exceptionnelles avec remboursement.

Session project for course **420-DW4-AS** at Collège LaSalle. Built with ASP.NET Core MVC (.NET 9), Entity Framework Core 9, ASP.NET Identity and SQL Server LocalDB.

**Team:** Isabelle — @IsadoraEaston · Xuefeng — @NexPathArchitect

## What the app does

**Parent side**

1. The parent adds a child (allergies, food preferences).
2. The administrator approves or rejects the registration.
3. Once approved, the parent browses the calendar, can favorite meals, and orders a meal.
4. Ordering, modification and cancellation are allowed until 8:30 AM on the meal day.
5. A cancellation before the cutoff refunds the meal as credit to the parent's balance.
6. The parent can send a message through the contact form.

**Administrator side**

1. Manages meals (price, allergens, active/inactive) and plans the menus (3 meals per open day).
2. Approves or rejects registrations; a rejection cancels and refunds still-editable orders.
3. Reviews the day's orders (read-only, totals per meal).
4. Closes an exceptional day: all orders are cancelled and refunded as credit.
5. Reads and marks parent messages as read.

## Who it is for

- Parents who manage their children's meals.
- The school cafeteria administration.
- A classroom demo project showing an ASP.NET Core MVC architecture with a service layer and EF Core.

## Demo flow

```text
Parent : register a child → admin approval → order from the calendar
        → modify / cancel before 8:30 AM → refund as credit

Admin  : registration request → approve / reject
        → reject: cancel + refund editable orders
        → day closure: cancel and refund all of the day's orders
```

## Quick app tour

**Administrator**

1. Sign in with the administrator account.
2. **Inscriptions**: approve a pending child, or reject one with a reason.
3. **Meals**: review the meal list, price and allergens.
4. **Menus**: check the day's menu (3 meals).
5. **Daily orders**: review the list and totals per meal.
6. **Messages**: open a message and mark it as read.

**Parent**

1. Sign in with a parent account.
2. **My children**: review the profile, allergy and status.
3. **Calendar**: pick a meal and order.
4. **Credits**: review the balance and transaction history.

## Test accounts

| Role | Email |
|------|-------|
| Administrator | admin@smartlunch.test |
| Parent | parent1@smartlunch.test |
| Parent | parent2@smartlunch.test |

The demo password is defined in `SmartLunch/Data/IdentitySeeder.cs`; these are local classroom accounts with no real access.

## Requirements

- .NET SDK 9.0
- SQL Server LocalDB
- `dotnet-ef` command-line tool (terminal only): `dotnet tool install --global dotnet-ef`

## Installation and run

**Visual Studio**

1. Clone the repository: <https://github.com/IsadoraEaston/SmartLunch>
2. Open `SmartLunch.slnx`.
3. Apply the migrations (`Update-Database` in the Package Manager Console), then press F5.

**Command line**

```bash
git clone https://github.com/IsadoraEaston/SmartLunch.git
dotnet ef database update --project SmartLunch
dotnet run --project SmartLunch --launch-profile http
```

Address: <https://localhost:7129> (Visual Studio) or <http://localhost:5065> (command line).

Roles, test accounts and demo data (allergies, meals, menus) are created automatically on startup in development. The demo menus cover weekdays from November 16 to December 18, 2026; two professional development days are closed (November 20 and December 4).

To reset the demo database, run `scripts/reset-demo.sql`, then start the application once. Demo children must be registered and approved again.

## How to test

The project does not include an automated test project; validation goes through manual walkthroughs.

1. Start the application and sign in with a parent account, then an administrator account.
2. Follow the **Quick app tour** above on both the parent and administrator sides.
3. Check the business rules: 8:30 AM cutoff, one active order per child per day, credit refund after cancellation or rejection.

## Technology stack

- C# / .NET 9
- ASP.NET Core MVC (Razor views)
- Entity Framework Core 9 (SqlServer)
- ASP.NET Core Identity (roles and authentication)
- SQL Server LocalDB
- Static assets (CSS, JS) in `wwwroot/`

## Project architecture

```text
Browser (Razor views)
  → Controllers (Controllers / Controllers/Admin)
  → Services (OrderService, CreditService)
  → EF Core (ApplicationDbContext)
  → SQL Server LocalDB

ASP.NET Identity: roles and authentication (cross-cutting layer)
```

The order and credit rules live in the service layer, shared by both sides; the controller only passes identifiers, and the price is read back from the database.

## Repository structure

```text
SmartLunch/
  Controllers/        parent and admin controllers
    Admin/            registrations, meals, menus, daily orders, messages
  Models/             entities, viewmodels, enums
  Services/           order and credit logic (interfaces + implementations)
  Data/               ApplicationDbContext, seeders, migrations
  Views/              Razor views (Parent, Admin, Shared)
  Areas/Identity/     ASP.NET Identity pages
  wwwroot/            CSS, JS, static assets
scripts/
  reset-demo.sql      reset the demo database
docs/
  report, ER diagram, architecture, order-credit flow
```

## Configuration

Settings are in `SmartLunch/appsettings.json`:

- `SmartLunch:ExtraPortionFee`: extra portion fee ($0.75).
- `SmartLunch:OrderCutoffHour` / `OrderCutoffMinute`: order cutoff time (8:30 AM).
- `ConnectionStrings:DefaultConnection`: LocalDB connection string.

## Business rules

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

## Current status and known limits

- The main demo chains work: child registration, approval, ordering, modification/cancellation before the cutoff, credit refund; on the admin side, approval/rejection with refund of editable orders, day closure, daily orders and message inbox.
- There is no credit top-up screen: the balance comes only from refunds and credits.
- No automated tests are included; validation relies on manual walkthroughs.
- No online payment is integrated; credits are not tied to any real wallet.

## Privacy and demo data

- The demo children, meals, menus and orders are fictional data.
- Email addresses use the `.test` domain; no real personal information is stored.
- The database is a LocalDB database local to the development machine.

## Troubleshooting

- **Database not found / connection error**: apply the migrations (`dotnet ef database update --project SmartLunch`) and make sure SQL Server LocalDB is running.
- **`dotnet-ef` not recognized**: install the tool with `dotnet tool install --global dotnet-ef`, then reopen the terminal.
- **Port already in use**: change the port in `SmartLunch/Properties/launchSettings.json` or run the http profile (5065).
- **Reset demo data**: run `scripts/reset-demo.sql`, then restart the application; demo children must be registered and approved again.
- **Price input rejected**: use a dot for the decimal point when typing; the display uses a comma under the fr-CA culture.
- **Migration error**: only one person creates migrations; a pushed migration must not be edited.

## Documentation

| File | Description |
|---|---|
| [`docs/rapport.md`](docs/rapport.md) | Project report |
| [`docs/er-diagram.md`](docs/er-diagram.md) | Database diagram |
| [`docs/architecture.md`](docs/architecture.md) | Architecture overview |
| [`docs/order-credit-flow.md`](docs/order-credit-flow.md) | Order and credit flow |

## Repository

<https://github.com/IsadoraEaston/SmartLunch>
