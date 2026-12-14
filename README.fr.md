# SmartLunch — Documentation (Français)

Application de commande de repas scolaire. Projet de session du cours **420-DW4-AS** au Collège LaSalle.

> Version anglaise : [README.en.md](./README.en.md)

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

1. Cloner le dépôt : <https://github.com/IsadoraEaston/SmartLunch>
2. Appliquer les migrations : `dotnet ef database update --project SmartLunch`.
3. Lancer l'application : `dotnet run --project SmartLunch --launch-profile http`.

Adresse : <https://localhost:7129> (Visual Studio) ou <http://localhost:5065> (ligne de commande).

Les rôles, les comptes de test et les données de démonstration (allergies, repas, menus) sont créés automatiquement au démarrage en environnement de développement. Les menus de démonstration couvrent les jours de semaine du 16 novembre au 18 décembre 2026 ; deux journées pédagogiques y sont fermées (20 novembre et 4 décembre).

Pour remettre la base de démonstration à zéro, exécuter `scripts/reset-demo.sql`, puis relancer l'application une fois. Les enfants de démo sont à réinscrire et à approuver.

## Comptes de test

| Rôle | Courriel | Mot de passe |
|------|-----------|--------------|
| Administrateur | admin@smartlunch.test | `Test123!` |
| Parent | parent1@smartlunch.test | `Test123!` |
| Parent | parent2@smartlunch.test | `Test123!` |

## Fonctionnalités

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

## Configuration

Les paramètres se trouvent dans `SmartLunch/appsettings.json` :

- `SmartLunch:ExtraPortionFee` : frais de portion supplémentaire (0,75 $).
- `SmartLunch:OrderCutoffHour` / `OrderCutoffMinute` : heure limite de commande (8 h 30).
- `ConnectionStrings:DefaultConnection` : chaîne de connexion LocalDB.

## Structure du projet

- `SmartLunch/Controllers` : contrôleurs administratifs et parentaux
- `SmartLunch/Models` : entités, viewmodels et énumérations
- `SmartLunch/Services` : logique de commande et de crédit
- `SmartLunch/Data` : contexte EF Core, seeders et migrations
- `SmartLunch/Views` : vues Razor
- `SmartLunch/Areas/Identity` : pages Identity

## Résolution des problèmes courants

- **Base introuvable / erreur de connexion** : appliquer les migrations (`dotnet ef database update --project SmartLunch`) et vérifier que SQL Server LocalDB est démarré.
- **`dotnet-ef` n'est pas reconnu** : installer l'outil `dotnet tool install --global dotnet-ef`, puis rouvrir le terminal.
- **Port déjà utilisé** : modifier le port dans `SmartLunch/Properties/launchSettings.json` ou lancer le profil http (5065).
- **Données de démonstration à réinitialiser** : exécuter `scripts/reset-demo.sql`, puis relancer l'application ; les enfants de démo doivent être réinscrits et approuvés.
- **Saisie du prix refusée** : utiliser le point pour la décimale à la saisie ; l'affichage utilise la virgule en culture fr-CA.
- **Erreur de migration** : une seule personne crée les migrations ; une migration déjà poussée ne doit pas être modifiée.

## Documentation

- [Rapport](./docs/rapport.md)
- [Diagramme de la base de données](./docs/er-diagram.md)
- [Architecture](./docs/architecture.md)
- [Flux commande et crédit](./docs/order-credit-flow.md)

## Dépôt

<https://github.com/IsadoraEaston/SmartLunch>

## Équipe

- Isabelle — @IsadoraEaston : côté Parent, entités et contexte de données
- Xuefeng — @NexPathArchitect : côté Administrateur, services de commande et de crédit
