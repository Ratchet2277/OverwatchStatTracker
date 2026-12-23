# OverwatchStatTracker

Suivi personnel des parties classées Overwatch, avec un backend .NET 10, une API REST, une interface Flutter Web et PostgreSQL. Les parties sont saisies manuellement ; le mode sélectionné détermine les saisons, files, cartes, héros et statistiques disponibles.

## Démarrage avec Docker

1. Copier `.env.example` vers `.env`.
2. Remplacer les mots de passe et `AUTH_JWT_SIGNING_KEY` par des valeurs uniques. La clé JWT doit contenir au moins 32 octets UTF-8.
3. Vérifier `AUTH_ADMIN_EMAIL` et `AUTH_ADMIN_PASSWORD` pour créer le compte Admin local au premier démarrage, ou configurer OIDC.
4. Lancer la pile :

```sh
docker compose up --build
```

L’application Web est servie sur `http://localhost:8080` par défaut. PostgreSQL est créé, migré et seedé par l’API ; le seed ajoute les données manquantes sans écraser les modifications existantes. Les données PostgreSQL sont conservées dans le volume `postgres_data`.

Les clés de `.env` sont en `UPPER_SNAKE_CASE` et Compose les traduit vers la configuration ASP.NET. Si tu as déjà un `.env`, renomme ses anciennes clés avant de lancer les nouvelles configurations ; le tableau de correspondance est dans `docs/configuration.md`.

## Développement

### Backend .NET

La solution se trouve dans `OverwatchStatTracker.slnx` et utilise .NET 10. Les migrations sont dans `DAL/Migrations`; la factory design-time lit `ConnectionStrings__TrackerDB`.

```sh
dotnet tool restore
dotnet build OverwatchStatTracker.slnx
dotnet test OverwatchStatTracker.slnx
```

Les tests d’intégration PostgreSQL utilisent Testcontainers et requièrent un daemon Docker disponible. Pour lancer une migration en local, définir `ConnectionStrings__TrackerDB`, puis exécuter `dotnet tool run dotnet-ef -- migrations list --project DAL/DAL.csproj`.

En environnement `Development`, la commande CLI ajoute des parties au compte indiqué ; elle ne migre pas et ne seede pas la base. Il faut configurer `ConnectionStrings__TrackerDB` et sélectionner une saison existante :

```sh
ASPNETCORE_ENVIRONMENT=Development dotnet run --project OverwatchTracker.Api -- generate-test-games --email admin@example.test --season-id 1 --count 30 --seed 1234
```

`--count` est compris entre 1 et 500 (20 par défaut) et `--seed` rend les valeurs pseudo-aléatoires reproductibles. Dans le panel admin, l’onglet « Test data » n’apparaît que lorsque l’API confirme qu’elle tourne en `Development` ; les parties sont enregistrées durablement pour le compte admin connecté et affectent ses statistiques.

#### Rider : lancer et déboguer l’application

Rider importe le profil `OverwatchTracker.Api` de `OverwatchTracker.Api/Properties/launchSettings.json`. Il lance l’API sur `http://localhost:5000`, active Swagger pour ce profil et ouvre `http://localhost:5000/api/swagger/index.html`. Le fichier partagé `.run/Flutter Web (local API).run.xml` lance Flutter Web sur le port `5001` et le relie à cette API. Il faut démarrer les deux configurations pour utiliser le front en mode debug.

Prérequis : Rider avec les plugins .NET, Flutter et Docker, le SDK Flutter, et une connexion Docker configurée dans Rider. Pour démarrer PostgreSQL avec le dépôt, copier `.env.example` vers `.env`, puis lancer `docker compose up -d postgres`. Les secrets utilisés par le profil API restent dans User Secrets et ne sont pas enregistrés dans les profils partagés :

```sh
dotnet user-secrets set --project OverwatchTracker.Api/OverwatchTracker.Api.csproj "ConnectionStrings:TrackerDB" "Host=localhost;Port=5432;Database=overwatch_tracker;Username=overwatch_tracker;Password=replace-this-database-password;GSS Encryption Mode=Disable"
dotnet user-secrets set --project OverwatchTracker.Api/OverwatchTracker.Api.csproj "Auth:Jwt:SigningKey" "local-development-signing-key-change-this-before-use-123456"
```

Le profil API autorise CORS uniquement depuis les origines Flutter locales `http://localhost:5001` et `http://127.0.0.1:5001`. Pour les autres profils, configurer `Cors__AllowedOrigins` explicitement ; dans le `.env` utilisé par Compose, la clé correspondante est `CORS_ALLOWED_ORIGINS`. Dans Docker, le front nginx et l’API partagent la même origine et CORS reste désactivé par défaut.

La configuration partagée `.run/Docker Compose (development).run.xml` lance la pile API de développement avec `docker-compose.yml` et `docker-compose.dev.yml`, en reconstruisant les images. Après avoir configuré une connexion Docker dans Rider et copié `.env.example` vers `.env`, sélectionnez `Docker Compose (development)` dans les configurations d’exécution. Le front nginx de production n’est pas démarré ; l’API est disponible sur `http://localhost:8080`, et PostgreSQL utilise le volume dédié `postgres_dev_data`. Arrêter cette configuration ne supprime pas le volume ni les données.

### Flutter Web

Le projet Flutter se trouve dans `front/`. Il utilise `web/config.json` à l’exécution pour l’URL API ; le conteneur nginx le génère depuis `API_BASE_URL`.

```sh
cd front
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Pour un développement local où l’API n’est pas proxifiée par nginx, définir `API_BASE_URL` avec `--dart-define=API_BASE_URL=...` au lancement ou au build Flutter.

### Contrats OpenAPI et génération Flutter

Le backend définit les contrats OpenAPI ; les modèles et sérialiseurs Dart générés se trouvent dans `front/lib/api/generated/`, sont ignorés par Git et ne doivent pas être édités manuellement. Pour lancer la génération localement sans base de données, exporte d’abord le contrat puis exécute le générateur :

```sh
dotnet run --project OverwatchTracker.Api/OverwatchTracker.Api.csproj --configuration Release -- export-openapi /tmp/overwatch-openapi.json
OPENAPI_SPEC_FILE=/tmp/overwatch-openapi.json bash scripts/generate-api-client.sh
```

Pour un développement API conteneurisé avec régénération automatique, copie `.env.example` vers `.env`, puis lance `docker compose -f docker-compose.yml -f docker-compose.dev.yml up --build`. Cette configuration utilise un volume PostgreSQL distinct, le watcher OpenAPI et une API accessible sur `http://localhost:8080`; elle ne démarre pas le front nginx de production. La CI génère les modèles avant analyse/tests/build Flutter. Le Dockerfile du front exporte aussi le contrat et génère les modèles pendant le build release, sans dépendre d’une API ou d’une base de données en cours d’exécution. Voir `docs/api-contracts.md`.

## Fonctionnalités

- Modes 5v5, 6v6 Open Queue et Stadium ; saisons par mode, regroupées par `SeasonGroup`.
- Rang enregistré par palier, division et progression, avec un score dérivé pour les graphiques.
- Historique paginé et statistiques par héros, file, jour, heure et évolution du rang.
- Authentification locale JWT et OIDC côté serveur, activables par variables d’environnement.
- CRUD admin du catalogue, création rapide de groupes de saison et édition des pools.

Voir `docs/architecture.md`, `docs/configuration.md`, `docs/deployment.md` et `docs/admin.md` pour les détails. L’import de parties par captures d’écran reste hors périmètre actuel ; il est décrit dans la section « Évolutions futures » du plan de migration.
