# Guide de déploiement — SmartLunch

Ce guide décrit les étapes pour installer, configurer, initialiser la base de données, exécuter et tester l'application de manière autonome. Pour la présentation des fonctionnalités et les règles métier, voir le [rapport](./rapport.md) et le [parcours commande → crédit](./order-credit-flow.md).

## 1. Prérequis

| Outil | Rôle | Remarque |
|---|---|---|
| SDK .NET 9.0 | Compilation et exécution de l'application | Projet ciblant `net9.0` |
| SQL Server LocalDB | Base de données locale | Installé avec Visual Studio |
| Outil CLI `dotnet-ef` | Appliquer les migrations en ligne de commande | `dotnet tool install --global dotnet-ef`, puis rouvrir le terminal |
| `sqlcmd` | Exécuter les scripts `.sql` et `reset-demo.bat` | Facultatif : on peut ouvrir les `.sql` dans SQL Server Object Explorer (Visual Studio) ou SSMS et les exécuter manuellement |

## 2. Récupérer le code

Dépôt GitHub : <https://github.com/IsadoraEaston/SmartLunch>

```bash
git clone https://github.com/IsadoraEaston/SmartLunch.git
cd SmartLunch
```

Solution : `SmartLunch.slnx` ; projet : `SmartLunch/SmartLunch.csproj`.

## 3. Configuration

Les paramètres se trouvent dans `SmartLunch/appsettings.json` :

- `ConnectionStrings:DefaultConnection` : chaîne de connexion LocalDB. La base est créée automatiquement par les migrations ; aucun compte ni mot de passe SQL n'est requis (Trusted_Connection).
- `SmartLunch:ExtraPortionFee` : frais de portion supplémentaire (0,75 $).
- `SmartLunch:OrderCutoffHour` / `SmartLunch:OrderCutoffMinute` : heure limite de commande (8 h 30).

## 4. Initialisation de la base de données

### 4.1 Appliquer les migrations

Les migrations Code First se trouvent dans `SmartLunch/Data/Migrations/`.

**Visual Studio** : Console du gestionnaire de packages → `Update-Database`.

**Ligne de commande** :

```bash
dotnet ef database update --project SmartLunch
```

### 4.2 Données de démarrage (seeders)

Au premier lancement, l'application crée automatiquement, en environnement de développement :

1. **Rôles** (`IdentitySeeder.SeedRolesAsync`) : `Parent` et `Administrator`.
2. **Comptes de démonstration** (`IdentitySeeder.SeedUsersAsync`) : administrateur et comptes parent.
3. **Données de base** (`DbSeeder.SeedAsync`) : allergies, 15 repas et menus du 16 novembre au 18 décembre 2026 (deux journées pédagogiques fermées : 20 novembre et 4 décembre). Le seeder ne fait rien si la base contient déjà des données (pas de doublons).

## 5. Exécution de l'application

**Visual Studio**

1. Ouvrir `SmartLunch.slnx`.
2. Appliquer les migrations (`Update-Database`).
3. Lancer avec F5.

**Ligne de commande**

```bash
dotnet ef database update --project SmartLunch
dotnet run --project SmartLunch --launch-profile http
```

Adresses : <https://localhost:7129> (Visual Studio) ou <http://localhost:5065> (profil http en ligne de commande).

## 6. Comptes de démonstration

| Rôle | Courriel | Mot de passe |
|------|----------|--------------|
| Administrateur | admin@smartlunch.test | `Test123!` |
| Parent | parent1@smartlunch.test | `Test123!` |
| Parent | parent2@smartlunch.test | `Test123!` |

Les trois comptes partagent le mot de passe `Test123!`. Ce sont des comptes fictifs de cours en domaine `.test`, sans accès réel.

## 7. Données de démonstration et réinitialisation

Les scripts se trouvent dans `scripts/`.

| Script | Rôle |
|---|---|
| `reset-demo.sql` | Vide les commandes, crédits, favoris, enfants, messages, menus, repas et allergies ; remet les soldes à zéro. Les comptes et rôles sont conservés. |
| `seed-demo-data.sql` | Réajoute les enfants, commandes, favoris, messages et soldes de crédit de démonstration. |
| `reset-demo.bat` | Remise à zéro en quatre étapes (voir ci-dessous). |

**Réinitialisation manuelle**

1. Exécuter `reset-demo.sql`.
2. Démarrer l'application une fois : le `DbSeeder` recrée les allergies, les repas et les menus.
3. Exécuter `seed-demo-data.sql` pour ajouter enfants, commandes, favoris, messages et soldes de crédit.

**Remise à zéro en un clic** : double-cliquer sur `scripts/reset-demo.bat`. Le script :

1. Arrête le site SmartLunch en cours (le cas échéant).
2. Exécute `reset-demo.sql`.
3. Démarre l'application une fois pour que le seeder recrée menus et repas.
4. Exécute `seed-demo-data.sql`.

> Note : les deux « recharges » de démonstration utilisent le type de transaction Remboursement (le modèle n'a pas de type « recharge ») ; l'interface les étiquette donc « Remboursement (annulation) ». C'est un artefact des données de démonstration, pas un problème fonctionnel.

## 8. Vérification manuelle

Le projet ne contient pas de projet de test automatisé ; la validation repose sur des parcours manuels.

1. Démarrer l'application et se connecter avec un compte parent, puis avec le compte administrateur.
2. Côté Parent : consulter les enfants, commander au calendrier, consulter les crédits.
3. Côté Administrateur : approuver ou rejeter une inscription, consulter les repas et menus, les commandes du jour, la boîte de messages.
4. Vérifier les règles métier : limite de 8 h 30, une seule commande active par enfant et par jour, remboursement en crédit après annulation ou rejet.

## 9. Dépannage

- **Base introuvable / erreur de connexion** : appliquer les migrations (`dotnet ef database update --project SmartLunch`) et vérifier que SQL Server LocalDB est démarré.
- **`dotnet-ef` n'est pas reconnu** : installer l'outil `dotnet tool install --global dotnet-ef`, puis rouvrir le terminal.
- **Port déjà utilisé** : modifier le port dans `SmartLunch/Properties/launchSettings.json` ou lancer le profil http (5065).
- **`sqlcmd` introuvable** : installer les outils en ligne de commande SQL Server, ou exécuter les scripts `.sql` manuellement dans SQL Server Object Explorer / SSMS.
- **Données de démonstration à réinitialiser** : exécuter `scripts/reset-demo.bat` (ou `reset-demo.sql` puis `seed-demo-data.sql`), puis relancer l'application.
- **Saisie du prix refusée** : utiliser le point pour la décimale à la saisie ; l'affichage utilise la virgule en culture fr-CA.
- **Erreur de migration** : une seule personne crée les migrations ; une migration déjà poussée ne doit pas être modifiée.
