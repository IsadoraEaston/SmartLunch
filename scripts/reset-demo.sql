-- Réinitialise la base de démonstration SmartLunch.
--
-- À exécuter avant la présentation, ou après une série de tests.
--
-- Efface : commandes, transactions de crédit, favoris, enfants, messages de
-- contact, menus, repas et allergies. Remet les soldes de crédit à zéro.
-- Les comptes de test et les rôles sont conservés.
--
-- Après avoir exécuté ce script, démarrer l'application une seule fois :
-- le DbSeeder recrée les allergies, les 15 repas et les menus du
-- 16 novembre au 18 décembre 2026 (jours de semaine).
--
-- Attention : le DbSeeder ne recrée PAS les enfants, les commandes, les
-- favoris ni les messages de contact. Après la réinitialisation, réinscrire
-- les enfants de démo et les approuver avant la présentation.
--
-- Exemple avec LocalDB :
--   sqlcmd -S "(localdb)\mssqllocaldb" -d aspnet-SmartLunch-a7f2591a-a196-45b3-ab7e-fc5a43b6c853 -E -i scripts\reset-demo.sql

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

-- 1. Transactions de crédit (référencent une commande)
DELETE FROM CreditTransactions;

-- 2. Commandes
DELETE FROM Orders;

-- 3. Repas favoris des enfants
DELETE FROM FavoriteMeals;

-- 4. Messages de contact
DELETE FROM ContactMessages;

-- 5. Allergies des enfants
DELETE FROM ChildAllergies;

-- 6. Enfants inscrits
DELETE FROM Children;

-- 7. Repas rattachés aux menus
DELETE FROM DailyMenuMeals;

-- 8. Allergies des repas
DELETE FROM MealAllergies;

-- 9. Menus journaliers
DELETE FROM DailyMenus;

-- 10. Repas du catalogue
DELETE FROM Meals;

-- 11. Allergies du catalogue
DELETE FROM Allergies;

-- 12. Soldes de crédit remis à zéro
UPDATE AspNetUsers
SET CreditBalance = 0;

COMMIT TRANSACTION;

-- Vérification : tous les compteurs doivent être à 0 après l'exécution.
SELECT
    (SELECT COUNT(*) FROM Children)          AS Children,
    (SELECT COUNT(*) FROM Orders)            AS Orders,
    (SELECT COUNT(*) FROM CreditTransactions) AS Credits,
    (SELECT COUNT(*) FROM FavoriteMeals)     AS Favorites,
    (SELECT COUNT(*) FROM ContactMessages)   AS Contacts,
    (SELECT COUNT(*) FROM DailyMenus)        AS Menus,
    (SELECT COUNT(*) FROM Meals)             AS Meals,
    (SELECT COUNT(*) FROM Allergies)         AS Allergies;
