<div align="center">

# SmartLunch

**La commande de repas scolaire pour les parents et le personnel de la cantine.**
Enfants, allergies, menus mensuels, approbations, commandes du jour et remboursements dans une application ASP.NET Core MVC.

![.NET](https://img.shields.io/badge/.NET-9-512BD4?logo=dotnet&logoColor=white)
![ASP.NET MVC](https://img.shields.io/badge/ASP.NET%20Core-MVC-8B511F?logo=dotnet&logoColor=white)
![EF Core](https://img.shields.io/badge/EF%20Core-9.0-512BD4)
![Identity](https://img.shields.io/badge/ASP.NET%20Identity-Auth-5C2D91)
![SQL Server](https://img.shields.io/badge/SQL%20Server-LocalDB-CC2927?logo=sqlserver&logoColor=white)

[English](README.md) · [Français](README.fr.md)

</div>

---

## Le problème

Coordonner les repas scolaires, c'est complexe : les parents gèrent leurs enfants, les allergies et un menu mensuel, tandis que l'administration de la cantine doit approuver les inscriptions, planifier les repas, suivre les commandes du jour et gérer les fermetures exceptionnelles avec remboursement. Les tableurs et les appels téléphoniques ne suivent pas qui a commandé quoi, qui détient un crédit, ni ce qui se passe après une annulation.

## La solution

SmartLunch réunit les deux côtés dans la même application, les règles de commande et de crédit étant appliquées côté serveur.

| | Fonctionnalité | Détail |
|---|---|---|
| 👨‍👩‍👧 | **Compte parent** | Inscrire un enfant (allergies, préférences), mettre des repas en favoris et commander au calendrier mensuel. |
| ✅ | **Circuit d'approbation** | L'admin approuve ou rejette les inscriptions ; un rejet annule et rembourse les commandes encore modifiables. |
| 📅 | **Menu mensuel** | Trois repas par journée ouverte ; les journées fermées sont indiquées ; une seule commande active par enfant et par jour. |
| ⏰ | **Limite 8 h 30** | Commander, modifier ou annuler jusqu'à 8 h 30 le jour même ; une journée passée est fermée à toute opération. |
| 💳 | **Remboursements en crédit** | Une annulation avant la limite rembourse le repas en crédit ; un seul remboursement par commande. |
| 🍽️ | **Repas et menus** | L'admin gère les repas (prix, allergènes, actif/inactif) et planifie le menu du jour. |
| 📋 | **Commandes du jour** | Liste en lecture seule avec les totaux par repas ; boîte de messages, marque comme lu. |
| 🔒 | **Sécurisé par conception** | Prix et crédits calculés côté serveur ; un parent ne voit que ses propres enfants ; les rôles Identity séparent parent et admin. |

## Aperçu

| Mes enfants | Calendrier parent | Mes crédits |
|---|---|---|
| ![Mes enfants](docs/screenshots/parent-children.png) | ![Calendrier parent](docs/screenshots/parent-calendar.png) | ![Mes crédits](docs/screenshots/parent-credits.png) |

| Semaine commandée | Admin repas | Admin menus |
|---|---|---|
| ![Semaine commandée](docs/screenshots/parent-order-week.png) | ![Admin repas](docs/screenshots/admin-meals.png) | ![Admin menus](docs/screenshots/admin-menus.png) |

| Admin rejet + remboursement | Admin messages | Admin fermeture |
|---|---|---|
| ![Admin rejet + remboursement](docs/screenshots/admin-reject-refund.png) | ![Admin messages](docs/screenshots/admin-messages.png) | ![Admin fermeture](docs/screenshots/admin-closure-dec2.png) |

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

### Parcours rapide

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

### Comptes de test

| Rôle | Courriel | Mot de passe |
|------|-----------|--------------|
| Administrateur | admin@smartlunch.test | `Test123!` |
| Parent | parent1@smartlunch.test | `Test123!` |
| Parent | parent2@smartlunch.test | `Test123!` |

Les trois comptes de démo partagent le mot de passe `Test123!` ; ce sont des comptes fictifs de cours en domaine `.test`, sans accès réel.

## Technologies

- C# / .NET 9
- ASP.NET Core MVC (vues Razor)
- Entity Framework Core 9 (SqlServer)
- ASP.NET Core Identity (rôles et authentification)
- SQL Server LocalDB
- Ressources statiques (CSS, JS) dans `wwwroot/`

## Démarrer

### Prérequis

- .NET SDK 9.0
- SQL Server LocalDB
- Outil en ligne de commande `dotnet-ef` (terminal uniquement) : `dotnet tool install --global dotnet-ef`
- `sqlcmd` (outil en ligne de commande SQL Server), nécessaire uniquement pour exécuter `scripts/reset-demo.bat` ou les scripts `.sql`. Alternative : ouvrir les fichiers `.sql` dans SQL Server Object Explorer (Visual Studio) ou SSMS et les exécuter manuellement.

### Installation et lancement

Guide détaillé étape par étape : [`docs/DEPLOYMENT.md`](docs/DEPLOYMENT.md).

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

Pour restaurer la base de démonstration : exécuter `scripts/reset-demo.sql`, relancer l'application une fois pour que le seeder recrée les allergies, les repas et les menus, puis exécuter `scripts/seed-demo-data.sql` pour ajouter les enfants, commandes, favoris, messages et soldes de crédit de démo. `scripts/reset-demo.bat` enchaîne ces étapes en un clic.

Note : les deux « recharges » de démonstration utilisent le type de transaction Remboursement (le modèle n'a pas de type « recharge ») ; l'interface les étiquette donc « Remboursement (annulation) ». C'est un artefact des données de démonstration, pas un problème fonctionnel.

### Comment tester

Le projet ne contient pas de projet de test automatisé ; la validation se fait par des parcours manuels.

1. Lancer l'application et se connecter avec un compte parent puis administrateur.
2. Suivre le **Parcours rapide** ci-dessus côté Parent et côté Administrateur.
3. Vérifier les règles métier : limite de 8 h 30, une seule commande active par enfant et par jour, remboursement en crédit après annulation ou rejet.

## Architecture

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
  reset-demo.sql      efface les données de démo (commandes, enfants, messages, menus, repas, allergies)
  seed-demo-data.sql  réajoute les enfants, commandes, favoris, messages et soldes de crédit de démo
  reset-demo.bat      remise à zéro en un clic : effacement, relance de l'app, puis données de démo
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

## Évolutions possibles

- Écran de recharge de crédit, pour augmenter le solde au-delà des remboursements.
- Intégration d'un paiement en ligne relié à un vrai portefeuille.
- Projet de test automatisé (tests unitaires et d'intégration pour les règles commande/crédit).
- Notifications par courriel ou dans l'application pour les approbations, commandes et fermetures de journée.

## Données de démo et confidentialité

- Les enfants, repas, menus et commandes de démonstration sont des données fictives.
- Les adresses courriel utilisent le domaine `.test` ; aucune information personnelle réelle n'est enregistrée.
- La base est une base LocalDB locale à la machine de développement.

## Résolution des problèmes courants

- **Base introuvable / erreur de connexion** : appliquer les migrations (`dotnet ef database update --project SmartLunch`) et vérifier que SQL Server LocalDB est démarré.
- **`dotnet-ef` n'est pas reconnu** : installer l'outil `dotnet tool install --global dotnet-ef`, puis rouvrir le terminal.
- **Port déjà utilisé** : modifier le port dans `SmartLunch/Properties/launchSettings.json` ou lancer le profil http (5065).
- **Données de démonstration à réinitialiser** : exécuter `scripts/reset-demo.bat` (ou `reset-demo.sql` puis `seed-demo-data.sql`), puis relancer l'application.
- **Saisie du prix refusée** : utiliser le point pour la décimale à la saisie ; l'affichage utilise la virgule en culture fr-CA.
- **Erreur de migration** : une seule personne crée les migrations ; une migration déjà poussée ne doit pas être modifiée.

## Documentation

| Fichier | Description |
|---|---|
| [`docs/rapport.md`](docs/rapport.md) | Rapport de projet |
| [`docs/er-diagram.md`](docs/er-diagram.md) | Diagramme de la base de données |
| [`docs/architecture.md`](docs/architecture.md) | Vue d'ensemble de l'architecture |
| [`docs/order-credit-flow.md`](docs/order-credit-flow.md) | Flux commande et crédit |
| [`docs/DEPLOYMENT.md`](docs/DEPLOYMENT.md) | Guide de déploiement — installation, initialisation de la BD, comptes de démo |

> Le rapport de projet final est soumis séparément en document Word ; `docs/rapport.md` est la version markdown du dépôt.

## Équipe

Projet de session du cours **420-DW4-AS** au Collège LaSalle, décembre 2026.

**Équipe :**

- **Isabelle** — @IsadoraEaston · côté Parent, entités et données.
- **Xuefeng** — @NexPathArchitect · côté Administrateur, services de commande et de crédit.

<https://github.com/IsadoraEaston/SmartLunch>
