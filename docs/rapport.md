# Rapport de projet — SmartLunch

Projet final du cours **420-DW4-AS** au Collège LaSalle. État au 11 déc. 2026.

## 1. Contexte du projet

SmartLunch est une application web de commande de repas scolaires. L'application propose deux espaces :

- **Parent** : inscrire ses enfants, gérer leurs allergies et préférences, consulter le calendrier des menus, commander un repas, et suivre ses crédits.
- **Administrateur** : gérer le catalogue de repas et les menus, approuver les inscriptions, consulter les commandes du jour pour la cuisine, et fermer exceptionnellement une journée.

## 2. Équipe et répartition

Projet à deux, réparti par côté pour éviter de modifier les mêmes fichiers en même temps.

| Section | Contenu | Responsable |
|---|---|---|
| Fondation | Projet, Identity, rôles, DbContext, migrations, données de départ | Les deux |
| 2.1 | Gestion des enfants + page Contact | Doris |
| 2.2 | Calendrier mensuel des menus | Doris |
| 2.3 | Repas favoris | Doris |
| 2.4 | Écran de commande | Doris |
| 2.5 | Modification / annulation, règle 8 h 30, crédit | Xuefeng (service), Doris (écran) |
| 3.1 | CRUD repas + planification des menus | Xuefeng |
| 3.2 | Commandes du jour + totaux par repas | Xuefeng |
| 3.3 | Fermeture exceptionnelle avec crédits | Xuefeng |
| 5 | Contraintes et validation serveur | Les deux |

- **Doris Isabelle Easton** : côté Parent, entités et modèle de données, vues Parent.
- **Xuefeng** : côté Administrateur, services de commande et de crédit, vues Admin, seeders.

## 3. Stack technique

| Élément | Choix |
|---|---|
| Framework | ASP.NET Core MVC (.NET 9) |
| Accès aux données | Entity Framework Core 9, Code First + migrations |
| Base de données | SQL Server LocalDB |
| Authentification | ASP.NET Core Identity, rôles `Parent` et `Administrator` |
| Interface | Vues Razor, Bootstrap |
| API externe | Aucune : application autonome, aucun appel HTTP/REST vers un service tiers |
| Partage du code | Dépôt GitHub public, une branche par fonctionnalité, pull request relue avant fusion |

Conventions : classes et propriétés en anglais ; textes affichés en français ; culture fr-CA pour les dates et les prix.

## 4. Architecture

L'application suit le modèle **Modèle–Vue–Contrôleur**. Les règles métier (prix, délais, crédits) vivent dans les services, pas dans les vues.

- [Modèle de données (ER)](./er-diagram.md)
- [Diagramme de couches MVC](./architecture.md)
- [Parcours commande → crédit (séquence)](./order-credit-flow.md)

## 5. Fonctionnalités

### Côté Parent

- Fiche d'enfant : prénom, nom, classe, allergies, préférences alimentaires.
- Demande d'inscription en attente d'approbation administrative ; rejet avec raison visible par le parent.
- Calendrier mensuel : menus du mois, prix, allergènes de l'enfant signalés sur les repas, repas populaire (badge) ; les repas favoris s'ajoutent et se retirent en cliquant sur le cœur.

![Calendrier des repas d'un enfant : sélecteur d'enfant, mois en cours, légende (repas populaire, favori, allergène, portion supplémentaire) et repas proposés par journée.](./screenshots/parent-calendar.png)
- Commande depuis le calendrier : choix du repas, portion supplémentaire, prix total affiché ; modification et annulation avant la limite de 8 h 30. Lors d'une modification, l'ancienne commande est remboursée en crédit puis ce crédit paie la nouvelle ; le message de confirmation affiche le montant remboursé et le montant payé avec le crédit.
- Suivi des crédits : solde du parent et historique des transactions (remboursements, remboursements de fermeture, utilisation).
- Formulaire de contact avec historique « Lu / Non lu ».

### Côté Administrateur

- Catalogue des repas : nom, description, prix, végétarien, actif / inactif, allergènes.

![Gestion des repas : liste des repas avec nom, description, prix, indication végétarien, allergènes et état actif ; actions Modifier / Supprimer.](./screenshots/admin-meals.png)

- Planification des menus : un jour ouvert propose exactement 3 repas ; les journées fermées (pédagogiques ou exceptionnelles) n'ont pas de repas.

![Planification des menus : liste des journées avec état Ouverte / Fermée et repas prévus par journée, action Modifier.](./screenshots/admin-menus.png)

- Inscriptions : approuver ou rejeter un enfant, raison obligatoire en cas de rejet. En cas de rejet, les commandes actives encore modifiables de l'enfant sont annulées et remboursées en crédit au parent dans la même transaction ; les repas déjà servis ou en préparation restent actifs. Si un remboursement échoue, toute la transaction (rejet compris) est annulée.

- Commandes du jour : tableau des commandes actives (enfant, classe, repas, portion supplémentaire, allergies et préférences), totaux par repas, lecture seule.

![Commandes du jour : sélection d'une date, tableau des commandes actives (nom, prénom, classe, repas, portion supplémentaire, allergies, préférences) et total par repas.](./screenshots/admin-orders-2026-12-03.png)

- Fermeture exceptionnelle : annule les commandes du jour et crée un crédit pour chaque parent concerné.

![Fermeture exceptionnelle : journée marquée Fermée avec sa raison, et action de fermeture sur une journée ouverte.](./screenshots/admin-closure-dec2.png)

- Boîte de réception des messages : liste des demandes des parents, badge « Lu / Non lu », action pour marquer un message comme lu.

![Messages des parents : date, parent, enfant, message et état Lu / Non lu ; action Marquer comme lu.](./screenshots/admin-messages.png)

### Parcours d'utilisation

**Côté Parent**

1. Se connecter avec le compte Parent.
2. Inscrire un enfant (nom, classe, allergies, préférences alimentaires) ; la demande reste en attente d'approbation administrative.
3. Depuis le calendrier mensuel, choisir l'enfant ; consulter les menus du mois, les allergènes de l'enfant et les repas favoris.
4. Commander un repas pour un jour ouvert, avec ou sans portion supplémentaire ; le total est affiché avant confirmation.
5. Modifier ou annuler avant 08 h 30 le jour même ; l'annulation, ou l'ancienne commande lors d'une modification, est remboursée en crédit.
6. Suivre le solde et l'historique des crédits ; envoyer un message à l'administration via la page Contact.

**Côté Administrateur**

1. Se connecter avec le compte Administrateur.
2. Approuver ou rejeter les inscriptions en attente ; la raison est obligatoire en cas de rejet.
3. Gérer le catalogue des repas : ajouter, modifier, activer ou inactiver un repas.
4. Planifier les menus : associer exactement trois repas à chaque journée ouverte ; marquer les journées fermées.
5. Consulter les commandes du jour et les totaux par repas pour la cuisine (lecture seule).
6. Fermer exceptionnellement une journée : les commandes actives sont annulées et remboursées en crédit aux parents concernés.
7. Lire les messages des parents dans la boîte de réception.

### Services partagés

Les règles métier vivent dans les services, pas dans les vues : le formulaire n'envoie que des identifiants, le serveur relit toutes les valeurs en base.

- `OrderService` (logique de commande, côté serveur) :
  - `PlaceOrderAsync` : vérifie que l'enfant appartient au parent, est approuvé par l'administration, que la journée est ouverte et que le repas est actif et présent au menu ; refuse une deuxième commande active pour le même enfant le même jour ; relit le prix du repas en base et le copie dans la commande (`UnitPrice`, `ExtraFee`, `TotalPrice`), puis déduit le crédit disponible.
  - `ChangeOrderAsync` : rembourse l'ancienne commande puis crée la nouvelle, le tout dans une même transaction ; refuse si la journée est passée, après 08 h 30 le jour même, ou si l'enfant est revenu en attente d'approbation ; le montant remboursé et le montant payé avec le crédit sont renvoyés à l'écran de confirmation.
  - `CancelOrderAsync` : annule une commande active, avec le même délai que la modification.
  - `CanStillChange(DateOnly)` : règle de coupure partagée avec le calendrier ; les jours futurs sont libres, le jour même est bloqué après 08 h 30, une journée passée est fermée.
- `CreditService` (crédits et remboursements) :
  - `RefundOrderAsync` : rembourse une commande annulée ; refuse une deuxième fois si la commande est déjà remboursée ou non active ; le montant est relu depuis `Order.TotalPrice`, jamais envoyé par le formulaire.
  - `CloseDayAsync` : dans une transaction, annule toutes les commandes actives d'une journée, crédite chaque parent concerné et ferme la journée (plus aucune commande possible ce jour-là).
  - `UseCreditAsync` : déduit le crédit disponible pour une commande (transaction `Usage`, montant négatif) ; `GetBalanceAsync` et `GetTransactionsAsync` fournissent le solde actuel et l'historique, les plus récentes d'abord.

## 6. Contraintes vérifiées côté serveur

Vérifié dans le code, les services et la base. Les vérifications en lecture seule (accès par rôle, isolation parent, listes Admin) sont passées ; les tests UI bout en bout avec écriture en base (commande, modification, annulation, approbation, fermeture, marquage lu) sont prévus en phase de recette commune.

| # | Contrainte | Mise en œuvre |
|---|---|---|
| 1 | Un parent ne voit que ses propres enfants | Filtrage `ParentId` dans les contrôleurs Parent et le service ; enfant introuvable → 404 ; `ParentId` assigné côté serveur |
| 2 | Une seule commande active par enfant et par jour | Vérification dans `OrderService` + index unique filtré sur `(ChildId, Date)` où `Status = Active` |
| 3 | Exactement 3 repas par journée ouverte | Validation serveur dans `DailyMenusController` : 3 repas distincts et actifs ; journée fermée sans repas |
| 4 | Allergies affichées à la sélection | Croisement `MealAllergy` × `ChildAllergy` dans le calendrier → avertissement sous le repas |
| 5 | Délais de modification / annulation | `OrderService` : jour passé refusé ; jour même après 8 h 30 refusé ; jours futurs libres ; règle partagée avec le calendrier |
| 6 | Pas de deuxième crédit pour une commande | Garde dans `CreditService` + index unique sur `OrderId` pour les types remboursement |
| 7 | Journée fermée : aucune commande | Refus dans `OrderService` si `DailyMenu.IsClosed` |
| 8 | Prix et crédits calculés serveur | Le formulaire n'envoie que des identifiants ; prix relu depuis `Meal.Price`, frais de portion depuis la configuration ; remboursement relu depuis `Order.TotalPrice` |

Sécurité des rôles : contrôleurs Admin protégés par `[Authorize(Roles = Administrator)]` ; contrôleurs Parent par `[Authorize(Roles = Parent)]`.

## 7. Difficultés rencontrées et solutions

| Problème | Cause | Solution |
|---|---|---|
| Erreur en modifiant les allergies d'un enfant | EF suivait deux objets avec la même clé composée | Effacer en base avec `ExecuteDeleteAsync`, puis recréer l'association |
| Prix « 7.50 » refusé en fr-CA | La virgule est le séparateur décimal dans la culture française | Point pour la saisie, virgule pour l'affichage |
| Fermeture d'une journée passée rembourserait des repas déjà servis | L'ancienne action ne contrôlait pas la date | Contrôle `Date >= today` côté serveur ; formulaire masqué pour les jours passés |
| Projet « non sûr » pour Git | Un dépôt vide oublié dans le dossier personnel | Dépôt propre au projet, ancien dépôt supprimé |
| Push réussi, mais rien sur GitHub | Push fait avant le commit | Vérifier que « Changes » est vide avant chaque push |

Points non bloquants laissés pour la fin : regrouper les totaux par `MealId` plutôt que par nom ; séparer les badges d'allergie ; vérifier le sélecteur de date en culture fr-CA.

## 8. Collaboration avec GitHub

- `main` reste toujours fonctionnelle ; chaque fonctionnalité travaille sur sa branche `feature/...`.
- Chaque pull request est relue par l'autre avant la fusion ; la relecture a permis de trouver des bugs réels (fermeture d'un jour passé, retrait d'un repas déjà commandé, description absente).
- Les fichiers partagés (`Program.cs`, `_Layout`, migrations) sont annoncés avant d'être modifiés.
- Une seule personne crée les migrations à la fois ; une migration poussée n'est jamais modifiée.

## 9. État d'avancement et suites

**Fait et fusionné** : modèle de données et migrations ; enfants et Contact ; statut d'approbation et page Admin ; calendrier mensuel ; culture fr-CA ; gestion des repas et menus (3.1) ; commandes du jour (3.2) ; fermeture exceptionnelle avec remboursement (3.3) ; commande, modification et annulation côté parent (2.4 / 2.5) ; suivi des crédits et historique du parent ; boîte de réception Admin des messages ; règles des services de commande et de crédit ; rejet d'inscription avec remboursement des commandes encore modifiables (#23).

**Restant à compléter avant la remise** :

- Repas favoris (2.3) : ajout / retrait relié au serveur, relu et testé localement sur la branche PR #25 ; en attente de fusion dans `main`.
- Test bout en bout avec écriture : commande parent → consultation Admin → fermeture → crédit, puis recette des approbations et du marquage lu ; la base de démo est remise à zéro après les tests.
- Captures d'écran : déjà insérées (catalogue repas, planification des menus, commandes du jour, fermeture exceptionnelle, boîte de réception, calendrier parent). Restent à capturer : commande / modification / annulation côté parent, page crédits (solde + historique), approbation des inscriptions.
- Données de démonstration réinitialisées avec le script SQL, puis recréées par le `DbSeeder` ; répétition de la démonstration.

## 10. Conclusion

Le serveur décide de tout ce qui compte : identité du parent, prix, délai, crédit. Le formulaire ne transmet que des identifiants, et la base garantit les règles qui doivent tenir (une commande active par jour, un remboursement par commande). Le travail en relecture de code à deux a évité des bugs avant la fusion, et le dépôt par branches et pull requests est aussi un exercice de travail d'équipe en conditions réelles.

## Annexe

- Comptes de test et procédure de lancement : voir le [README](../README.md).
- Données de démonstration actuelles : 15 repas, 6 allergies, 25 menus (16 nov. – 18 déc. 2026), 69 associations repas–menu, 2 journées fermées (20 nov., 4 déc.).
