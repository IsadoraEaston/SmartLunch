-- SmartLunch : données de démonstration (complément après le reset-demo.sql)
--
-- À exécuter APRÈS le reset-demo.sql, puis un démarrage de l'application pour que
-- le DbSeeder recrée les allergies, les 15 repas et les menus.
--
-- Idempotent : on peut le relancer sans doublons. On référence les repas et les
-- allergies PAR NOM (pas par Id), car les Id auto-incrémentés ne sont pas
-- stables entre deux reset.
--
-- Ajoute : 10 enfants (Approuvé / En attente / Rejeté) + allergies, favoris,
-- commandes (dont 6 actives sur jours à venir), transactions de crédit, messages.
-- Le solde de chaque parent est recalculé comme somme des transactions.
-- Deux inscriptions en attente : Zoe à approuver, Jade à rejeter en démo
-- (son commande active sera annulée et remboursée par le rejet).
-- Horodatage : SYSDATETIME() (heure locale), pour rester cohérent avec le
-- DateTime.Now utilisé par l'application (ne pas utiliser SYSUTCDATETIME/UTC).
--
-- Exemple :
--   sqlcmd -S "(localdb)\mssqllocaldb" -d aspnet-SmartLunch-a7f2591a-a196-45b3-ab7e-fc5a43b6c853 -E -i scripts\seed-demo-data.sql

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

DECLARE @Marie nvarchar(450) = (SELECT Id FROM AspNetUsers WHERE UserName = 'parent1@smartlunch.test');
DECLARE @Luc   nvarchar(450) = (SELECT Id FROM AspNetUsers WHERE UserName = 'parent2@smartlunch.test');

-- =====================================================================
-- 1. Enfants (Statut : 0 = En attente, 1 = Approuvé, 2 = Rejeté)
-- =====================================================================

IF NOT EXISTS (SELECT 1 FROM Children WHERE FirstName = 'Élodie'  AND LastName = 'Tremblay')
INSERT INTO Children (FirstName, LastName, ClassNumber, FoodPreferences, ParentId, RejectionReason, Status)
VALUES ('Élodie',  'Tremblay', 'E-31', NULL,                  @Marie, NULL, 1);
IF NOT EXISTS (SELECT 1 FROM Children WHERE FirstName = 'Thomas' AND LastName = 'Tremblay')
INSERT INTO Children (FirstName, LastName, ClassNumber, FoodPreferences, ParentId, RejectionReason, Status)
VALUES ('Thomas',  'Tremblay', 'E-31', 'Sans ketchup',        @Marie, NULL, 1);
IF NOT EXISTS (SELECT 1 FROM Children WHERE FirstName = 'Léa'    AND LastName = 'Tremblay')
INSERT INTO Children (FirstName, LastName, ClassNumber, FoodPreferences, ParentId, RejectionReason, Status)
VALUES ('Léa',     'Tremblay', 'E-42', 'Aime les légumes',    @Marie, NULL, 1);
IF NOT EXISTS (SELECT 1 FROM Children WHERE FirstName = 'Zoe'    AND LastName = 'Tremblay')
INSERT INTO Children (FirstName, LastName, ClassNumber, FoodPreferences, ParentId, RejectionReason, Status)
VALUES ('Zoe',     'Tremblay', 'E-42', NULL,                   @Marie, NULL, 0); -- à approuver en démo
IF NOT EXISTS (SELECT 1 FROM Children WHERE FirstName = 'Nathan' AND LastName = 'Tremblay')
INSERT INTO Children (FirstName, LastName, ClassNumber, FoodPreferences, ParentId, RejectionReason, Status)
VALUES ('Nathan',  'Tremblay', 'E-31', 'Sans fromage',         @Marie, NULL, 1);
IF NOT EXISTS (SELECT 1 FROM Children WHERE FirstName = 'Camille' AND LastName = 'Tremblay')
INSERT INTO Children (FirstName, LastName, ClassNumber, FoodPreferences, ParentId, RejectionReason, Status)
VALUES ('Camille', 'Tremblay', 'E-42', 'Légumes seulement',    @Marie, NULL, 1);

IF NOT EXISTS (SELECT 1 FROM Children WHERE FirstName = 'Marc'  AND LastName = 'Dubois')
INSERT INTO Children (FirstName, LastName, ClassNumber, FoodPreferences, ParentId, RejectionReason, Status)
VALUES ('Marc',  'Dubois', 'E-33', 'Sans mayonnaise',        @Luc, NULL, 1);
IF NOT EXISTS (SELECT 1 FROM Children WHERE FirstName = 'Alice' AND LastName = 'Dubois')
INSERT INTO Children (FirstName, LastName, ClassNumber, FoodPreferences, ParentId, RejectionReason, Status)
VALUES ('Alice', 'Dubois', 'E-33', NULL,                      @Luc, N'Allergies non confirmées par le service infirmerie', 2);
IF NOT EXISTS (SELECT 1 FROM Children WHERE FirstName = 'Félix' AND LastName = 'Dubois')
INSERT INTO Children (FirstName, LastName, ClassNumber, FoodPreferences, ParentId, RejectionReason, Status)
VALUES ('Félix', 'Dubois', 'E-33', 'Sans sauce soja',        @Luc, NULL, 1);
IF NOT EXISTS (SELECT 1 FROM Children WHERE FirstName = 'Jade'  AND LastName = 'Dubois')
INSERT INTO Children (FirstName, LastName, ClassNumber, FoodPreferences, ParentId, RejectionReason, Status)
VALUES ('Jade',   'Dubois', 'E-33', 'Sans oignons',          @Luc, NULL, 0); -- à rejeter en démo (commande remboursée)

-- =====================================================================
-- 2. Allergies des enfants (rattachées par nom d'allergène)
-- =====================================================================

DECLARE @Elodie int = (SELECT Id FROM Children WHERE FirstName = 'Élodie'  AND LastName = 'Tremblay');
DECLARE @Thomas int = (SELECT Id FROM Children WHERE FirstName = 'Thomas' AND LastName = 'Tremblay');
DECLARE @Lea    int = (SELECT Id FROM Children WHERE FirstName = 'Léa'    AND LastName = 'Tremblay');
DECLARE @Nathan int = (SELECT Id FROM Children WHERE FirstName = 'Nathan' AND LastName = 'Tremblay');
DECLARE @Marc   int = (SELECT Id FROM Children WHERE FirstName = 'Marc'   AND LastName = 'Dubois');
DECLARE @Felix  int = (SELECT Id FROM Children WHERE FirstName = 'Félix'  AND LastName = 'Dubois');
DECLARE @Jade   int = (SELECT Id FROM Children WHERE FirstName = 'Jade'   AND LastName = 'Dubois');

IF NOT EXISTS (SELECT 1 FROM ChildAllergies WHERE ChildId = @Elodie AND AllergyId = (SELECT Id FROM Allergies WHERE Name = N'Arachides'))
INSERT INTO ChildAllergies (ChildId, AllergyId) SELECT @Elodie, Id FROM Allergies WHERE Name = N'Arachides';
IF NOT EXISTS (SELECT 1 FROM ChildAllergies WHERE ChildId = @Thomas AND AllergyId = (SELECT Id FROM Allergies WHERE Name = N'Gluten'))
INSERT INTO ChildAllergies (ChildId, AllergyId) SELECT @Thomas, Id FROM Allergies WHERE Name = N'Gluten';
IF NOT EXISTS (SELECT 1 FROM ChildAllergies WHERE ChildId = @Lea    AND AllergyId = (SELECT Id FROM Allergies WHERE Name = N'Produits laitiers'))
INSERT INTO ChildAllergies (ChildId, AllergyId) SELECT @Lea,    Id FROM Allergies WHERE Name = N'Produits laitiers';
IF NOT EXISTS (SELECT 1 FROM ChildAllergies WHERE ChildId = @Nathan AND AllergyId = (SELECT Id FROM Allergies WHERE Name = N'Œufs'))
INSERT INTO ChildAllergies (ChildId, AllergyId) SELECT @Nathan, Id FROM Allergies WHERE Name = N'Œufs';
IF NOT EXISTS (SELECT 1 FROM ChildAllergies WHERE ChildId = @Marc   AND AllergyId = (SELECT Id FROM Allergies WHERE Name = N'Poisson'))
INSERT INTO ChildAllergies (ChildId, AllergyId) SELECT @Marc,   Id FROM Allergies WHERE Name = N'Poisson';
IF NOT EXISTS (SELECT 1 FROM ChildAllergies WHERE ChildId = @Felix  AND AllergyId = (SELECT Id FROM Allergies WHERE Name = N'Soja'))
INSERT INTO ChildAllergies (ChildId, AllergyId) SELECT @Felix,  Id FROM Allergies WHERE Name = N'Soja';

-- =====================================================================
-- 3. Favoris (enfant × repas, repas rattaché par nom)
-- =====================================================================

IF NOT EXISTS (SELECT 1 FROM FavoriteMeals WHERE ChildId = @Elodie AND MealId = (SELECT Id FROM Meals WHERE Name = N'Lasagne maison'))
INSERT INTO FavoriteMeals (ChildId, MealId) SELECT @Elodie, Id FROM Meals WHERE Name = N'Lasagne maison';
IF NOT EXISTS (SELECT 1 FROM FavoriteMeals WHERE ChildId = @Thomas AND MealId = (SELECT Id FROM Meals WHERE Name = N'Burger de bœuf'))
INSERT INTO FavoriteMeals (ChildId, MealId) SELECT @Thomas, Id FROM Meals WHERE Name = N'Burger de bœuf';
IF NOT EXISTS (SELECT 1 FROM FavoriteMeals WHERE ChildId = @Lea    AND MealId = (SELECT Id FROM Meals WHERE Name = N'Macaroni au fromage'))
INSERT INTO FavoriteMeals (ChildId, MealId) SELECT @Lea,    Id FROM Meals WHERE Name = N'Macaroni au fromage';

-- =====================================================================
-- 4. Commandes (prix recopiés depuis le repas ; portion suppl. 0,75 $)
--    Statut : 0 = Active, 1 = Annulée.
-- =====================================================================

-- Élodie · 02/12 · Lasagne maison + portion suppl. · ANNULÉE
IF NOT EXISTS (SELECT 1 FROM Orders WHERE ChildId = @Elodie AND Date = '2026-12-02')
INSERT INTO Orders (ChildId, MealId, Date, HasExtraPortion, UnitPrice, ExtraFee, TotalPrice, Status, CreatedAt, CancelledAt)
SELECT @Elodie, m.Id, '2026-12-02', 1, m.Price, 0.75, m.Price + 0.75, 1, SYSDATETIME(), SYSDATETIME()
FROM Meals m WHERE m.Name = N'Lasagne maison';

-- Élodie · 03/12 · Doigts de poulet + portion suppl. · ACTIVE (historique)
IF NOT EXISTS (SELECT 1 FROM Orders WHERE ChildId = @Elodie AND Date = '2026-12-03')
INSERT INTO Orders (ChildId, MealId, Date, HasExtraPortion, UnitPrice, ExtraFee, TotalPrice, Status, CreatedAt, CancelledAt)
SELECT @Elodie, m.Id, '2026-12-03', 1, m.Price, 0.75, m.Price + 0.75, 0, SYSDATETIME(), NULL
FROM Meals m WHERE m.Name = N'Doigts de poulet';

-- Thomas · 15/12 · Crêpes jambon et fromage · ACTIVE
IF NOT EXISTS (SELECT 1 FROM Orders WHERE ChildId = @Thomas AND Date = '2026-12-15')
INSERT INTO Orders (ChildId, MealId, Date, HasExtraPortion, UnitPrice, ExtraFee, TotalPrice, Status, CreatedAt, CancelledAt)
SELECT @Thomas, m.Id, '2026-12-15', 0, m.Price, 0.00, m.Price, 0, SYSDATETIME(), NULL
FROM Meals m WHERE m.Name = N'Crêpes jambon et fromage';

-- Nathan · 15/12 · Boulettes végé + portion suppl. · ACTIVE
IF NOT EXISTS (SELECT 1 FROM Orders WHERE ChildId = @Nathan AND Date = '2026-12-15')
INSERT INTO Orders (ChildId, MealId, Date, HasExtraPortion, UnitPrice, ExtraFee, TotalPrice, Status, CreatedAt, CancelledAt)
SELECT @Nathan, m.Id, '2026-12-15', 1, m.Price, 0.75, m.Price + 0.75, 0, SYSDATETIME(), NULL
FROM Meals m WHERE m.Name = N'Boulettes végé';

-- Léa · 16/12 · Macaroni au fromage + portion suppl. · ACTIVE
IF NOT EXISTS (SELECT 1 FROM Orders WHERE ChildId = @Lea AND Date = '2026-12-16')
INSERT INTO Orders (ChildId, MealId, Date, HasExtraPortion, UnitPrice, ExtraFee, TotalPrice, Status, CreatedAt, CancelledAt)
SELECT @Lea, m.Id, '2026-12-16', 1, m.Price, 0.75, m.Price + 0.75, 0, SYSDATETIME(), NULL
FROM Meals m WHERE m.Name = N'Macaroni au fromage';

-- Marc · 17/12 · Pizza pochette · ACTIVE
IF NOT EXISTS (SELECT 1 FROM Orders WHERE ChildId = @Marc AND Date = '2026-12-17')
INSERT INTO Orders (ChildId, MealId, Date, HasExtraPortion, UnitPrice, ExtraFee, TotalPrice, Status, CreatedAt, CancelledAt)
SELECT @Marc, m.Id, '2026-12-17', 0, m.Price, 0.00, m.Price, 0, SYSDATETIME(), NULL
FROM Meals m WHERE m.Name = N'Pizza pochette';

-- Félix · 17/12 · Burger de bœuf + portion suppl. · ACTIVE
IF NOT EXISTS (SELECT 1 FROM Orders WHERE ChildId = @Felix AND Date = '2026-12-17')
INSERT INTO Orders (ChildId, MealId, Date, HasExtraPortion, UnitPrice, ExtraFee, TotalPrice, Status, CreatedAt, CancelledAt)
SELECT @Felix, m.Id, '2026-12-17', 1, m.Price, 0.75, m.Price + 0.75, 0, SYSDATETIME(), NULL
FROM Meals m WHERE m.Name = N'Burger de bœuf';

-- Jade · 16/12 · Pâtes sauce Alfredo · ACTIVE (sera annulée + remboursée au rejet)
IF NOT EXISTS (SELECT 1 FROM Orders WHERE ChildId = @Jade AND Date = '2026-12-16')
INSERT INTO Orders (ChildId, MealId, Date, HasExtraPortion, UnitPrice, ExtraFee, TotalPrice, Status, CreatedAt, CancelledAt)
SELECT @Jade, m.Id, '2026-12-16', 0, m.Price, 0.00, m.Price, 0, SYSDATETIME(), NULL
FROM Meals m WHERE m.Name = N'Pâtes sauce Alfredo';

-- =====================================================================
-- 5. Transactions de crédit
--    Type : 0 = Remboursement, 1 = Remboursement fermeture, 2 = Utilisation.
-- =====================================================================

DECLARE @OElodieAnnule int = (SELECT Id FROM Orders WHERE ChildId = @Elodie AND Date = '2026-12-02');

-- Remboursement de la commande annulée (fermeture / tempête), montant = total
IF NOT EXISTS (SELECT 1 FROM CreditTransactions WHERE OrderId = @OElodieAnnule)
INSERT INTO CreditTransactions (ParentId, OrderId, Amount, Type, Date, Reason)
SELECT @Marie, o.Id, o.TotalPrice, 1, o.CancelledAt, N'Tempête de neige — école fermée'
FROM Orders o WHERE o.Id = @OElodieAnnule;

-- Recharges de démonstration (aucune page de recharge en production).
-- Soldes visés avant démo : Marie 9,00 $ · Luc 3,00 $.
-- Après le rejet de Jade, sa commande de 7,00 $ est remboursée : Luc passe à 10,00 $.
-- Type 0 (Remboursement) utilisé par commodité : l'énumération n'a pas de type
-- « recharge » ; l'étiquette affichée est donc « Remboursement (annulation) ».
-- C'est un artefact des données de démonstration, à expliquer si le prof demande.
IF NOT EXISTS (SELECT 1 FROM CreditTransactions WHERE ParentId = @Marie AND Reason LIKE N'Recharge%')
INSERT INTO CreditTransactions (ParentId, OrderId, Amount, Type, Date, Reason)
VALUES (@Marie, NULL, 30.25, 0, SYSDATETIME(), N'Recharge de crédit (démonstration)');
IF NOT EXISTS (SELECT 1 FROM CreditTransactions WHERE ParentId = @Luc AND Reason LIKE N'Recharge%')
INSERT INTO CreditTransactions (ParentId, OrderId, Amount, Type, Date, Reason)
VALUES (@Luc, NULL, 25.00, 0, SYSDATETIME(), N'Recharge de crédit (démonstration)');

-- Débits Usage sur chaque commande active (montant = total de la commande).
INSERT INTO CreditTransactions (ParentId, OrderId, Amount, Type, Date, Reason)
SELECT c.ParentId, o.Id, -o.TotalPrice, 2, o.CreatedAt,
       N'Crédit utilisé pour une commande · ' + CONVERT(varchar(10), o.Date, 120)
FROM Orders o JOIN Children c ON o.ChildId = c.Id
WHERE o.Status = 0
  AND NOT EXISTS (SELECT 1 FROM CreditTransactions ct WHERE ct.OrderId = o.Id AND ct.Type = 2);

-- =====================================================================
-- 6. Messages de contact
-- =====================================================================

IF NOT EXISTS (SELECT 1 FROM ContactMessages WHERE ParentId = @Marie AND ChildId = @Elodie)
INSERT INTO ContactMessages (ParentId, ChildId, Message, SentAt, IsRead)
VALUES (@Marie, @Elodie, N'Bonjour, je voudrais confirmer le repas de jeudi pour Élodie. Merci.', SYSDATETIME(), 0);

IF NOT EXISTS (SELECT 1 FROM ContactMessages WHERE ParentId = @Luc AND ChildId = @Marc)
INSERT INTO ContactMessages (ParentId, ChildId, Message, SentAt, IsRead)
VALUES (@Luc, @Marc, N'Bonjour, est-il possible de changer le repas de Marc pour la semaine prochaine ? Merci.', SYSDATETIME(), 1);

-- =====================================================================
-- 7. Recalcul des soldes : solde = somme des transactions du parent
-- =====================================================================

UPDATE AspNetUsers
SET CreditBalance = ISNULL((SELECT SUM(Amount) FROM CreditTransactions ct WHERE ct.ParentId = AspNetUsers.Id), 0);

COMMIT TRANSACTION;

-- Vérification : 10 enfants, 8 commandes, 3 favoris, 2 messages.
SELECT
    (SELECT COUNT(*) FROM Children)            AS Children,
    (SELECT COUNT(*) FROM Orders)              AS Orders,
    (SELECT COUNT(*) FROM FavoriteMeals)       AS Favorites,
    (SELECT COUNT(*) FROM ContactMessages)     AS Contacts,
    (SELECT COUNT(*) FROM ChildAllergies)      AS ChildAllergies;

SELECT FirstName, LastName, Status FROM Children ORDER BY ParentId, Id;
SELECT UserName, CreditBalance FROM AspNetUsers ORDER BY UserName;
