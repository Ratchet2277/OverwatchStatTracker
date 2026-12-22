# Configuration

Le fichier `.env` utilisé par Docker Compose emploie exclusivement des noms `UPPER_SNAKE_CASE`. Compose les traduit vers les noms hiérarchiques ASP.NET indiqués dans le tableau ; pour un lancement direct de l’API ou les User Secrets, utiliser la colonne ASP.NET. Ne commitez jamais un vrai secret.

## Variables

| `.env` / Compose | ASP.NET direct | Obligatoire | Valeur par défaut / description |
|---|---|---:|---|
| `TRACKER_DB_CONNECTION_STRING` | `ConnectionStrings__TrackerDB` | Oui | Chaîne PostgreSQL. Dans Compose, utiliser `Host=postgres;Port=5432;Database=...;Username=...;Password=...`. |
| `DATABASE_AUTO_MIGRATE` | `Database__AutoMigrate` | Non | `true` : applique les migrations au démarrage. |
| `DATABASE_SEED` | `Database__Seed` | Non | `true` : insère les catalogues manquants et le groupe initial. |
| `OPENAPI_ENABLED` | `OpenApi__Enabled` | Non | `false` : expose Swagger UI sur `/api/swagger/index.html` et le document sur `/api/openapi/v1.json` lorsqu’il vaut `true`. À activer uniquement dans un environnement de confiance. |
| `CORS_ALLOWED_ORIGINS` | `Cors__AllowedOrigins` | Non | Liste optionnelle d’origines exactes séparées par `;`, par exemple `http://localhost:5001;http://127.0.0.1:5001`. Laisser vide si le front utilise le proxy nginx de même origine. |
| `AUTH_JWT_SIGNING_KEY` | `Auth__Jwt__SigningKey` | Oui | Clé aléatoire d’au moins 32 octets UTF-8. |
| `AUTH_JWT_ISSUER` | `Auth__Jwt__Issuer` | Non | `OverwatchStatTracker`. |
| `AUTH_JWT_ACCESS_TOKEN_MINUTES` | `Auth__Jwt__AccessTokenMinutes` | Non | Durée du JWT d’accès, `15` minutes. |
| `AUTH_JWT_REFRESH_TOKEN_DAYS` | `Auth__Jwt__RefreshTokenDays` | Non | Durée du refresh token, `30` jours. |
| `AUTH_LOCAL_ENABLED` | `Auth__Local__Enabled` | Non | `true` active register/login locaux ; `false` renvoie 404 pour ces routes. |
| `AUTH_LOCAL_ALLOW_REGISTRATION` | `Auth__Local__AllowRegistration` | Non | `false` désactive l’inscription publique. |
| `AUTH_ADMIN_EMAIL` | `Auth__Admin__Email` | Non | E-mail du compte Admin local bootstrapé au démarrage. |
| `AUTH_ADMIN_PASSWORD` | `Auth__Admin__Password` | Non | Mot de passe du compte Admin local ; fournir avec l’e-mail. |
| `AUTH_OIDC_ENABLED` | `Auth__Oidc__Enabled` | Non | `false` désactive OIDC. |
| `AUTH_OIDC_AUTHORITY` | `Auth__Oidc__Authority` | Si OIDC | URL de découverte OIDC de l’IdP. |
| `AUTH_OIDC_CLIENT_ID` | `Auth__Oidc__ClientId` | Si OIDC | Identifiant du client confidentiel. |
| `AUTH_OIDC_CLIENT_SECRET` | `Auth__Oidc__ClientSecret` | Si OIDC | Secret client, uniquement dans l’environnement. |
| `AUTH_OIDC_SCOPES` | `Auth__Oidc__Scopes` | Non | Scopes séparés par des espaces ; défaut `openid profile email`. |
| `AUTH_OIDC_GROUPS_CLAIM` | `Auth__Oidc__GroupsClaim` | Non | Claim de groupes, défaut `groups`. |
| `AUTH_OIDC_ADMIN_GROUP` | `Auth__Oidc__AdminGroup` | Si rôle Admin OIDC | Valeur de groupe qui donne le rôle `Admin`. |
| `AUTH_OIDC_DISPLAY_NAME` | `Auth__Oidc__DisplayName` | Non | Libellé du bouton OIDC. |
| `AUTH_ALLOWED_REDIRECT_URIS` | `Auth__AllowedRedirectUris` | Si OIDC | Liste exacte séparée par `;`, par exemple `https://tracker.example/auth.html;owtracker://auth`. |
| `APP_PUBLIC_URL` | `App__PublicUrl` | Si OIDC derrière proxy | URL publique du front ; l’API ajoute `/api/auth/oidc/signin-oidc` pour le callback IdP. |
| Compose interne | `DataProtection__KeyRingPath` | Compose | Réglé directement par Compose dans le conteneur ; son key ring est conservé sur le volume `data_protection_keys` et n’est pas à ajouter au `.env`. |
| `API_BASE_URL` | — | Non | URL de l’API côté Flutter ; la fournir avec `--dart-define=API_BASE_URL=...`. Compose utilise `/api` et nginx proxifie la requête. |
| `POSTGRES_DB` | — | Compose | Nom de la base créée par PostgreSQL. |
| `POSTGRES_USER` | — | Compose | Utilisateur PostgreSQL. |
| `POSTGRES_PASSWORD` | — | Compose | Mot de passe PostgreSQL. |
| `FRONT_PORT` | — | Compose | Port publié par nginx, défaut `8080`. |
| `API_PORT` | — | Compose de développement | Port local de l’API, défaut `8080`. |
| `ASPNETCORE_ENVIRONMENT` | `ASPNETCORE_ENVIRONMENT` | Compose | Environnement ASP.NET, défaut `Production`. |
| `OPENAPI_GENERATOR_VERSION` | — | Compose de développement, optionnel | Version du générateur pour le watcher ; défaut `7.12.0`. |
| `OPENAPI_POLL_SECONDS` | — | Compose de développement, optionnel | Intervalle de surveillance OpenAPI ; défaut `3` secondes. |

Pour un `.env` déjà existant, renommer les clés ASP.NET avec la correspondance ci-dessus (par exemple `Auth__Oidc__ClientSecret` devient `AUTH_OIDC_CLIENT_SECRET`). Le nom de la clé change, pas sa valeur. Pour un lancement direct hors Compose, conserver les noms ASP.NET hiérarchiques. ASP.NET accepte aussi `Auth__AllowedRedirectUris__0`, `Auth__AllowedRedirectUris__1`, etc. pour une liste configurée comme clés hiérarchiques.

## Bootstrap Admin

Au premier démarrage, l’API crée toujours le rôle `Admin`. Si le login local est actif et que `AUTH_ADMIN_EMAIL` et `AUTH_ADMIN_PASSWORD` sont fournis dans `.env` (ou `Auth__Admin__Email` et `Auth__Admin__Password` en configuration ASP.NET directe), elle crée ce compte s’il n’existe pas et lui attribue le rôle. Les mots de passe existants ne sont jamais remplacés au redémarrage.

Si les deux variables bootstrap sont absentes, aucun compte local n’est créé. Si une seule des deux est renseignée, le démarrage échoue avec une erreur de configuration explicite.

## OIDC avec Authentik

1. Créer un fournisseur OAuth2/OpenID avec Authorization Code et un client confidentiel.
2. Déclarer comme redirect URI IdP `https://tracker.example/api/auth/oidc/signin-oidc`.
3. Envoyer un claim de groupes, par exemple `groups`, et y inclure `overwatch-admins` pour les administrateurs.
4. Configurer les variables suivantes dans `.env` :

```dotenv
AUTH_OIDC_ENABLED=true
AUTH_OIDC_AUTHORITY=https://auth.example/application/o/overwatch/
AUTH_OIDC_CLIENT_ID=overwatch-tracker
AUTH_OIDC_CLIENT_SECRET=<secret>
AUTH_OIDC_SCOPES=openid profile email groups
AUTH_OIDC_GROUPS_CLAIM=groups
AUTH_OIDC_ADMIN_GROUP=overwatch-admins
AUTH_OIDC_DISPLAY_NAME=Authentik
APP_PUBLIC_URL=https://tracker.example
AUTH_ALLOWED_REDIRECT_URIS=https://tracker.example/auth.html;owtracker://auth
```

## OIDC avec Keycloak

Utiliser le realm comme `Authority`, un client de type confidentiel, le flux Authorization Code et `https://tracker.example/api/auth/oidc/signin-oidc` comme redirect URI. Mapper les groupes dans le claim `groups`, puis renseigner l’URL du realm, le secret, `AUTH_OIDC_ADMIN_GROUP` et la whitelist comme dans l’exemple Authentik.

Le retour vers Flutter ne transporte qu’un code à usage unique, valide 60 secondes. Les JWT sont renvoyés par `POST /api/auth/exchange`, jamais dans l’URL.

## Rider et Swagger local

`OverwatchTracker.Api/Properties/launchSettings.json` fournit le profil Rider/.NET `OverwatchTracker.Api` : il cible `http://localhost:5000`, active `OpenApi__Enabled` et ouvre l’interface Swagger. Swagger UI utilise le générateur OpenAPI ASP.NET Core existant, propose le schéma `Bearer` pour les opérations authentifiées et reste absent lorsque `OpenApi__Enabled=false`.

Les configurations Rider partagées incluent `.run/Flutter Web (local API).run.xml`, qui lance Flutter Web sur le port `5001` avec `API_BASE_URL=http://localhost:5000/api`. Le profil API autorise ces deux origines locales via CORS. Pour les secrets locaux, renseigner `ConnectionStrings:TrackerDB` et `Auth:Jwt:SigningKey` dans User Secrets du projet `OverwatchTracker.Api` ; ne pas ajouter de credentials à `launchSettings.json` ou `.run/`.

La configuration Docker de `.env.example` désactive Swagger par défaut. Swagger expose le contrat de l’API et permet d’envoyer des requêtes, y compris des opérations d’écriture : ne l’activer que sur un environnement de développement ou un réseau privé de confiance.

Pour générer les modèles Dart, voir `docs/api-contracts.md`. Le Compose de développement active OpenAPI pour le watcher ; le Compose de production ne démarre pas le watcher et garde OpenAPI désactivé par défaut.