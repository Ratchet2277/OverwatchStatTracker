# Contrat API et modèles Flutter

Le backend est la source de vérité des contrats : DTO, enums et schémas de requête viennent des contrôleurs et modèles du projet `Dto`. Le document OpenAPI est exposé sur `/api/openapi/v1.json` uniquement si `OpenApi__Enabled=true` en configuration ASP.NET directe (`OPENAPI_ENABLED=true` dans le `.env` Compose). La normalisation du schéma garde les enums en chaînes comme le JSON System.Text.Json et rend les nombres/listes compatibles avec le générateur Dart.

## Code généré

`front/lib/api/generated/model/` et `front/lib/api/generated/api_models.dart` sont générés depuis OpenAPI avec OpenAPI Generator `7.12.0` (`dart-dio`, sérialisation `json_serializable`). Ce dossier est ignoré par Git : il doit être généré avant l’analyse, les tests ou le build Flutter et ne doit pas être modifié à la main. Les modèles générés servent aux réponses et aux requêtes JSON ; les repositories gardent `Dio` et ses intercepteurs pour l’authentification, le refresh et la logique UI.

La génération locale requiert .NET 10, Flutter/Dart et Docker (ou un fichier OpenAPI existant). L’API peut exporter son contrat sans PostgreSQL ni secrets, en démarrant temporairement sur un port localhost dynamique :

```sh
dotnet run --project OverwatchTracker.Api/OverwatchTracker.Api.csproj --configuration Release -- export-openapi /tmp/overwatch-openapi.json
OPENAPI_SPEC_FILE=/tmp/overwatch-openapi.json bash scripts/generate-api-client.sh
```

Le script lance la version figée du générateur dans un conteneur sous le même UID/GID que l’utilisateur qui l’exécute, formate les modèles, puis exécute `build_runner` pour créer les fichiers `.g.dart`. Cela évite de créer des fichiers root dans le dossier temporaire monté depuis l’hôte et garantit que le nettoyage du dossier reste possible. Une installation Flutter locale doit pouvoir exécuter `flutter pub get`.

## Watcher Docker de développement

Copier `.env.example` vers `.env`, puis démarrer l’API, PostgreSQL et le watcher. Le fichier utilise les clés `UPPER_SNAKE_CASE` documentées dans `docs/configuration.md` :

```sh
docker compose -f docker-compose.yml -f docker-compose.dev.yml up --build
```

Cette surcharge utilise le volume PostgreSQL isolé `postgres_dev_data`, active OpenAPI uniquement pour l’API de développement et désactive le service `front` de production. `contract-watcher` surveille le document, `front/openapi-generator.yaml` et le script de génération ; dès qu’un de ces fichiers change, il régénère les modèles et les sérialiseurs. Le délai par défaut est de trois secondes (`OPENAPI_POLL_SECONDS`). La version d’OpenAPI Generator est `7.12.0` (`OPENAPI_GENERATOR_VERSION` permet un override temporaire).

Le front local peut être lancé sur le port `5001` avec `API_BASE_URL=http://localhost:8080/api`; le profil dev autorise ces origines CORS. L’API est publiée sur `API_PORT` (`8080` par défaut). Le watcher n’est pas inclus dans `docker-compose.yml` de production.

## CI GitHub Actions

`.github/workflows/validate.yml` exécute un test de permissions utilisant réellement OpenAPI Generator dans Docker, puis `dotnet test`. Il vérifie ensuite l’export du contrat sans base, génère les modèles et sérialiseurs, puis lance `flutter analyze`, `flutter test` et `flutter build web`. Les modèles absents du checkout ne sont donc pas une dérive : ils sont produits avant toute validation Flutter.

Le watcher de `docker-compose.dev.yml` lance Java directement dans son propre conteneur ; ce réglage UID/GID concerne le script `scripts/generate-api-client.sh` et la génération du workflow CI, pas le watcher.

Le `front/Dockerfile` reconstruit également le projet API dans une étape .NET, exporte le document sans démarrer PostgreSQL, génère les modèles dans l’étape Flutter puis compile le Web. L’image release est ainsi autonome et n’a pas besoin d’une API en cours d’exécution.