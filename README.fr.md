# SmartLunch — Documentation (Français)

[Français](README.fr.md) · [English](README.en.md)

**SmartLunch** is a school lunch ordering web application. Parents register their children and order from a monthly calendar; the administrator manages meals and menus, reviews registrations, follows the day's orders, and closes exceptional days with refunds.

**SmartLunch** est une application web de commande de repas scolaire. Les parents inscrivent leurs enfants et commandent à partir d'un calendrier mensuel ; l'administrateur gère les repas et les menus, approuve les inscriptions, suit les commandes du jour et ferme les journées exceptionnelles avec remboursement.

Projet de session du cours **420-DW4-AS** au Collège LaSalle. Réalisé en ASP.NET Core MVC (.NET 9), Entity Framework Core 9, ASP.NET Identity et SQL Server LocalDB.

**Équipe :** Isabelle — @IsadoraEaston · Xuefeng — @NexPathArchitect

## Ce que fait l'application

**Côté Parent**

1. Le parent ajoute un enfant (allergies, préférences alimentaires).
2. L'administrateur approuve ou rejette l'inscription.
3. Une fois approuvé, le parent consulte le calendrier, peut ajouter des repas en favoris et commande un repas.
4. La commande, la modification et l'annulation sont possibles jusqu'à 8 h 30 le jour même.
5. Une annulation avant la limite rembourse le repas en crédit sur le solde du parent.
6. Le parent peut envoyer un message via le formulaire de contact.

**Côté Administrateur**

1. Gère les repas (prix, allergènes, actif/inactif) et planifie les menus (3 repas par journée ouverte).
2. Approuve ou rejette les inscriptions ; un rejet annule et rembourse les commandes encore modifiables.
3. Consulte les commandes du jour (lecture seule, totaux par repas).
4. Ferme une journée exceptionnellement : toutes les commandes sont annulées et remboursées en crédit.
5. Lit et marque comme lues les messages des parents.

## À qui ça s'adresse

- Les parents qui gèrent les repas de leurs enfants.
- L'administration de la cantine scolaire.
- Un projet de démonstration de cours, illustrant une architecture ASP.NET Core MVC avec couche de services et EF Core.

## Flux de démonstration

```text
Parent : inscription d'un enfant → approbation admin → commande au calendrier
        → modification / annulation avant 8 h 30 → remboursement en crédit

Admin  : demande d'inscription → approbation / rejet
        → rejet : annulation + remboursement des commandes modifiables
        → fermeture de journée : annulation et remboursement de toutes les commandes du jour
```

## Parcours rapide

**Administrateur**

1. Se connecter avec le compte administrateur.
2. **Inscriptions** : approuver un enfant en attente, ou en rejeter un avec un motif.
3. **Repas** : consulter la liste des repas, le prix et les allergènes.
4. **Menus** : vérifier le menu du jour (3 repas).
5. **Commandes du jour** : consulter la liste et les totaux par repas.
6. **Messages** : ouvrir un message et le marquer comme lu.

**Parent**

1. Se connecter avec un compte parent.
2. **Mes enfants** : consulter la fiche, l'allergie et le statut de l'enfant.
3. **Calendrier** : choisir un repas et commander.
4. **Crédits** : consulter le solde et l'historique des transactions.

## Comptes de test

| Rôle | Courriel |
|------|-----------|
| Administrateur | admin@smartlunch.test |
| Parent | parent1@smartlunch.test |
| Parent | parent2@smartlunch.test |

Le mot de passe de démonstration est défini dans `SmartLunch/Data/IdentitySeeder.cs` ; ce sont des comptes locaux de cours, sans accès réel.

## Prérequis

- .NET SDK 9.0
- SQL Server LocalDB
- Outil en ligne de commande `dotnet-ef` (terminal uniquement) : `dotnet tool install --global dotnet-ef`

## Installation et lancement

**Visual Studio**

1. Cloner le dépôt : <https://github.com/IsadoraEaston/SmartLunch>
2. Ouvrir `SmartLunch.slnx`.
3. Appliquer les migrations (`Update-Database` dans la Console du gestionnaire de packages), puis lancer avec F5.

**Ligne de commande**

```bash
git clone https://github.com/IsadoraEaston/SmartLunch.git
dotnet ef database update --project SmartLunch
dotnet run --project SmartLunch --launch-profile http
```

Adresse : <https://localhost:7129> (Visual Studio) ou <http://localhost:5065> (ligne de commande).

Les rôles, les comptes de test et les données de démonstration (allergies, repas, menus) sont créés automatiquement au démarrage en environnement de développement. Les menus de démonstration couvrent les jours de semaine du 16 novembre au 18 décembre 2026 ; deux journées pédagogiques y sont fermées (20 novembre et 4 décembre).

Pour remettre la base de démonstration à zéro, exécuter `scripts/reset-demo.sql`, puis relancer l'application une fois. Les enfants de démo sont à réinscrire et à approuver.

## Comment tester

Le projet ne contient pas de projet de test automatisé ; la validation se fait par des parcours manuels.

1. Lancer l'application et se connecter avec un compte parent puis administrateur.
2. Suivre le **Parcours rapide** ci-dessus côté Parent et côté Administrateur.
3. Vérifier les règles métier : limite de 8 h 30, une seule commande active par enfant et par jour, remboursement en crédit après annulation ou rejet.

## Stack technologique

- C# / .NET 9
- ASP.NET Core MVC (vues Razor)
- Entity Framework Core 9 (SqlServer)
- ASP.NET Core Identity (rôles et authentification)
- SQL Server LocalDB
- Ressources statiques (CSS, JS) dans `wwwroot/`

## Architecture du projet

```text
Navigateur (vues Razor)
  → Contrôleurs (Controllers / Controllers/Admin)
  → Services (OrderService, CreditService)
  → EF Core (ApplicationDbContext)
  → SQL Server LocalDB

ASP.NET Identity : rôles et authentification (couche transverse)
```

Les règles de commande et de crédit vivent dans la couche Services, partagée par les deux côtés ; le contrôleur ne fait que transmettre les identifiants, le prix est relu en base.

## Structure du dépôt

```text
SmartLunch/
  Controllers/        contrôleurs Parent et Admin
    Admin/            inscriptions, repas, menus, commandes du jour, messages
  Models/             entités, viewmodels, énumérations
  Services/           logique de commande et de crédit (interfaces + implémentations)
  Data/               ApplicationDbContext, seeders, migrations
  Views/              vues Razor (Parent, Admin, Shared)
  Areas/Identity/     pages ASP.NET Identity
  wwwroot/            CSS, JS, ressources statiques
scripts/
  reset-demo.sql      remise à zéro de la base de démonstration
docs/
  rapport, diagramme ER, architecture, flux commande-crédit
```

## Configuration

Les paramètres se trouvent dans `SmartLunch/appsettings.json` :

- `SmartLunch:ExtraPortionFee` : frais de portion supplémentaire (0,75 $).
- `SmartLunch:OrderCutoffHour` / `OrderCutoffMinute` : heure limite de commande (8 h 30).
- `ConnectionStrings:DefaultConnection` : chaîne de connexion LocalDB.

## Règles appliquées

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

## État actuel et limites

- Les principaux parcours de démonstration fonctionnent : inscription d'un enfant, approbation, commande, modification/annulation avant la limite, remboursement en crédit ; côté admin, approbation/rejet avec remboursement des commandes modifiables, fermeture de journée, commandes du jour et boîte de messages.
- Il n'y a pas d'écran de recharge de crédit : le solde provient uniquement des remboursements et crédits.
- Aucun test automatisé n'est inclus ; la validation repose sur des parcours manuels.
- Aucun paiement en ligne n'est intégré ; les crédits ne sont reliés à aucun vrai portefeuille.

## Données de démo et confidentialité

- Les enfants, repas, menus et commandes de démonstration sont des données fictives.
- Les adresses courriel utilisent le domaine `.test` ; aucune information personnelle réelle n'est enregistrée.
- La base est une base LocalDB locale à la machine de développement.

## Résolution des problèmes courants

- **Base introuvable / erreur de connexion** : appliquer les migrations (`dotnet ef database update --project SmartLunch`) et vérifier que SQL Server LocalDB est démarré.
- **`dotnet-ef` n'est pas reconnu** : installer l'outil `dotnet tool install --global dotnet-ef`, puis rouvrir le terminal.
- **Port déjà utilisé** : modifier le port dans `SmartLunch/Properties/launchSettings.json` ou lancer le profil http (5065).
- **Données de démonstration à réinitialiser** : exécuter `scripts/reset-demo.sql`, puis relancer l'application ; les enfants de démo doivent être réinscrits et approuvés.
- **Saisie du prix refusée** : utiliser le point pour la décimale à la saisie ; l'affichage utilise la virgule en culture fr-CA.
- **Erreur de migration** : une seule personne crée les migrations ; une migration déjà poussée ne doit pas être modifiée.

## Documentation

| Fichier | Description |
|---|---|
| [`docs/rapport.md`](docs/rapport.md) | Rapport de projet |
| [`docs/er-diagram.md`](docs/er-diagram.md) | Diagramme de la base de données |
| [`docs/architecture.md`](docs/architecture.md) | Vue d'ensemble de l'architecture |
| [`docs/order-credit-flow.md`](docs/order-credit-flow.md) | Flux commande et crédit |

## Dépôt

<https://github.com/IsadoraEaston/SmartLunch>
