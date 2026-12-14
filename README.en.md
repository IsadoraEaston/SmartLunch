# SmartLunch — Documentation (English)

School lunch ordering application. Session project for course **420-DW4-AS** at Collège LaSalle.

> Version française : [README.fr.md](./README.fr.md)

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

1. Clone the repository: <https://github.com/IsadoraEaston/SmartLunch>
2. Apply the migrations: `dotnet ef database update --project SmartLunch`.
3. Run the application: `dotnet run --project SmartLunch --launch-profile http`.

Address: <https://localhost:7129> (Visual Studio) or <http://localhost:5065> (command line).

Roles, test accounts and demo data (allergies, meals, menus) are created automatically on startup in development. The demo menus cover weekdays from November 16 to December 18, 2026; two professional development days are closed (November 20 and December 4).

To reset the demo database, run `scripts/reset-demo.sql`, then start the application once. Demo children must be registered and approved again.

## Test accounts

| Role | Email | Password |
|------|-------|----------|
| Administrator | admin@smartlunch.test | `Test123!` |
| Parent | parent1@smartlunch.test | `Test123!` |
| Parent | parent2@smartlunch.test | `Test123!` |

## Features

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

## Configuration

Settings are in `SmartLunch/appsettings.json`:

- `SmartLunch:ExtraPortionFee`: extra portion fee ($0.75).
- `SmartLunch:OrderCutoffHour` / `OrderCutoffMinute`: order cutoff time (8:30 AM).
- `ConnectionStrings:DefaultConnection`: LocalDB connection string.

## Project structure

- `SmartLunch/Controllers`: admin and parent controllers
- `SmartLunch/Models`: entities, viewmodels and enums
- `SmartLunch/Services`: order and credit logic
- `SmartLunch/Data`: EF Core context, seeders and migrations
- `SmartLunch/Views`: Razor views
- `SmartLunch/Areas/Identity`: Identity pages

## Troubleshooting

- **Database not found / connection error**: apply the migrations (`dotnet ef database update --project SmartLunch`) and make sure SQL Server LocalDB is running.
- **`dotnet-ef` not recognized**: install the tool with `dotnet tool install --global dotnet-ef`, then reopen the terminal.
- **Port already in use**: change the port in `SmartLunch/Properties/launchSettings.json` or run the http profile (5065).
- **Reset demo data**: run `scripts/reset-demo.sql`, then restart the application; demo children must be registered and approved again.
- **Price input rejected**: use a dot for the decimal point when typing; the display uses a comma under the fr-CA culture.
- **Migration error**: only one person creates migrations; a pushed migration must not be edited.

## Documentation

- [Report](./docs/rapport.md)
- [Database diagram](./docs/er-diagram.md)
- [Architecture](./docs/architecture.md)
- [Order and credit flow](./docs/order-credit-flow.md)

## Repository

<https://github.com/IsadoraEaston/SmartLunch>

## Team

- Isabelle — @IsadoraEaston: parent side, entities and data context
- Xuefeng — @NexPathArchitect: administrator side, order and credit services
