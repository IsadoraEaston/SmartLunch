<div align="center">

# SmartLunch

**School lunch ordering for parents and cafeteria staff.**
Children, allergies, monthly menus, approvals, daily orders and refunds in one ASP.NET Core MVC application.

![.NET](https://img.shields.io/badge/.NET-9-512BD4?logo=dotnet&logoColor=white)
![ASP.NET MVC](https://img.shields.io/badge/ASP.NET%20Core-MVC-8B511F?logo=dotnet&logoColor=white)
![EF Core](https://img.shields.io/badge/EF%20Core-9.0-512BD4)
![Identity](https://img.shields.io/badge/ASP.NET%20Identity-Auth-5C2D91)
![SQL Server](https://img.shields.io/badge/SQL%20Server-LocalDB-CC2927?logo=sqlserver&logoColor=white)

[English](README.md) · [Français](README.fr.md)

</div>

---

## The problem

Coordinating school lunches is messy: parents juggle children, allergies and a monthly menu, while the cafeteria admin has to approve registrations, plan meals, follow the day's orders and handle exceptional closures with refunds. Spreadsheets and phone calls don't track who ordered what, who holds a credit, or what happens after a cancellation.

## The solution

SmartLunch brings both sides into the same application, with the order and credit rules enforced server-side.

| | Feature | Detail |
|---|---|---|
| 👨‍👩‍👧 | **Parent account** | Register a child (allergies, food preferences), favorite meals, and order from the monthly calendar. |
| ✅ | **Approval workflow** | Admin approves or rejects registrations; a rejection cancels and refunds still-editable orders. |
| 📅 | **Monthly menu** | Three meals per open day; closed days are marked; one active order per child per day. |
| ⏰ | **8:30 AM cutoff** | Order, modify or cancel until 8:30 on the meal day; past days are closed to any operation. |
| 💳 | **Credit refunds** | A cancellation before the cutoff refunds the meal as credit; one refund per order. |
| 🍽️ | **Meals & menus** | Admin manages meals (price, allergens, active/inactive) and plans the daily menu. |
| 📋 | **Daily orders** | Read-only order list with totals per meal; contact messages inbox, mark as read. |
| 🔒 | **Secure by design** | Prices and credits are calculated server-side; a parent sees only their own children; Identity roles separate parent and admin. |

## Preview

| Parent children | Parent calendar | Parent credits |
|---|---|---|
| ![Parent children](docs/screenshots/parent-children.png) | ![Parent calendar](docs/screenshots/parent-calendar.png) | ![Parent credits](docs/screenshots/parent-credits.png) |

| Parent order week | Admin meals | Admin menus |
|---|---|---|
| ![Parent order week](docs/screenshots/parent-order-week.png) | ![Admin meals](docs/screenshots/admin-meals.png) | ![Admin menus](docs/screenshots/admin-menus.png) |

| Admin reject refund | Admin messages | Admin closure |
|---|---|---|
| ![Admin reject refund](docs/screenshots/admin-reject-refund.png) | ![Admin messages](docs/screenshots/admin-messages.png) | ![Admin closure](docs/screenshots/admin-closure-dec2.png) |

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

### Quick app tour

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

### Test accounts

| Role | Email | Password |
|------|-------|----------|
| Administrator | admin@smartlunch.test | `Test123!` |
| Parent | parent1@smartlunch.test | `Test123!` |
| Parent | parent2@smartlunch.test | `Test123!` |

All three demo accounts share the password `Test123!`; these are fictional `.test` classroom accounts with no real access.

## Technologies

- C# / .NET 9
- ASP.NET Core MVC (Razor views)
- Entity Framework Core 9 (SqlServer)
- ASP.NET Core Identity (roles and authentication)
- SQL Server LocalDB
- Static assets (CSS, JS) in `wwwroot/`

## Getting started

### Requirements

- .NET SDK 9.0
- SQL Server LocalDB
- `dotnet-ef` command-line tool (terminal only): `dotnet tool install --global dotnet-ef`
- `sqlcmd` (SQL Server command-line tools), only needed to run `scripts/reset-demo.bat` or the `.sql` scripts. Alternative: open the `.sql` files in SQL Server Object Explorer (Visual Studio) or SSMS and run them manually.

### Installation and run

Full step-by-step guide: [`docs/DEPLOYMENT.md`](docs/DEPLOYMENT.md) (FR).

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

To restore the demo baseline: run `scripts/reset-demo.sql`, start the application once so the seeder recreates allergies, meals and menus, then run `scripts/seed-demo-data.sql` to add the demo children, orders, favorites, messages and credit balances. `scripts/reset-demo.bat` runs these steps in one click.

Note: the two demo "credit top-ups" use the Refund transaction type (the model has no top-up type), so the UI labels them "Remboursement (annulation)"; this is a seed-data artifact, not a functional issue.

### How to test

The project does not include an automated test project; validation goes through manual walkthroughs.

1. Start the application and sign in with a parent account, then an administrator account.
2. Follow the **Quick app tour** above on both the parent and administrator sides.
3. Check the business rules: 8:30 AM cutoff, one active order per child per day, credit refund after cancellation or rejection.

## Architecture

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
  reset-demo.sql      clear demo data (orders, children, messages, menus, meals, allergies)
  seed-demo-data.sql  re-add demo children, orders, favorites, messages and credit balances
  reset-demo.bat      one-click reset: clear, start app to reseed menus, then seed demo data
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

## Possible improvements

- Credit top-up screen, so the balance can be increased beyond refunds.
- Online payment integration tied to a real wallet.
- Automated test project (unit and integration tests for the order/credit rules).
- Email or in-app notifications for approvals, orders and day closures.

## Privacy and demo data

- The demo children, meals, menus and orders are fictional data.
- Email addresses use the `.test` domain; no real personal information is stored.
- The database is a LocalDB database local to the development machine.

## Troubleshooting

- **Database not found / connection error**: apply the migrations (`dotnet ef database update --project SmartLunch`) and make sure SQL Server LocalDB is running.
- **`dotnet-ef` not recognized**: install the tool with `dotnet tool install --global dotnet-ef`, then reopen the terminal.
- **Port already in use**: change the port in `SmartLunch/Properties/launchSettings.json` or run the http profile (5065).
- **Reset demo data**: run `scripts/reset-demo.bat` (or `reset-demo.sql` followed by `seed-demo-data.sql`), then restart the application.
- **Price input rejected**: use a dot for the decimal point when typing; the display uses a comma under the fr-CA culture.
- **Migration error**: only one person creates migrations; a pushed migration must not be edited.

## Documentation

| File | Description |
|---|---|
| [`docs/rapport.md`](docs/rapport.md) | Project report |
| [`docs/er-diagram.md`](docs/er-diagram.md) | Database diagram |
| [`docs/architecture.md`](docs/architecture.md) | Architecture overview |
| [`docs/order-credit-flow.md`](docs/order-credit-flow.md) | Order and credit flow |
| [`docs/DEPLOYMENT.md`](docs/DEPLOYMENT.md) | Deployment guide — installation, database setup, demo accounts (FR) |

> The final project report is submitted separately as a Word document; `docs/rapport.md` is the in-repository markdown version.

## Team

Session project for course **420-DW4-AS** at Collège LaSalle, December 2026.

**Team:**

- **Isabelle** — @IsadoraEaston · Parent side, entities and data.
- **Xuefeng** — @NexPathArchitect · Admin side, order and credit services.

<https://github.com/IsadoraEaston/SmartLunch>
