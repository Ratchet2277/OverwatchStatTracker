# Configuration

La configuration de l’API suit la convention ASP.NET `Section__Key`. En Docker, les valeurs viennent du fichier `.env` et sont transmises au conteneur API. Ne commitez jamais un vrai secret.

## Variables

| Variable | Obligatoire | Valeur par défaut / description |
|---|---:|---|
| `ConnectionStrings__TrackerDB` | Oui | Chaîne PostgreSQL. Dans Compose, utiliser `Host=postgres;Port=5432;Database=...;Username=...;Password=...`. |
| `Database__AutoMigrate` | Non | `true` : applique les migrations au démarrage. |
| `Database__Seed` | Non | `true` : insère les catalogues manquants et le groupe initial. |
| `OpenApi__Enabled` | Non | `false` : expose Swagger UI sur `/api/swagger/index.html` et le document sur `/api/openapi/v1.json` lorsqu’il vaut `true`. À activer uniquement dans un environnement de confiance. |
| `Cors__AllowedOrigins` | Non | Liste optionnelle d’origines exactes séparées par `;`, par exemple `http://localhost:5001;http://127.0.0.1:5001`. Laisser vide si le front utilise le proxy nginx de même origine. |
| `Auth__Jwt__SigningKey` | Oui | Clé aléatoire d’au moins 32 octets UTF-8. |
| `Auth__Jwt__Issuer` | Non | `OverwatchStatTracker`. |
| `Auth__Jwt__AccessTokenMinutes` | Non | Durée du JWT d’accès, `15` minutes. |
| `Auth__Jwt__RefreshTokenDays` | Non | Durée du refresh token, `30` jours. |
| `Auth__Local__Enabled` | Non | `true` active register/login locaux ; `false` renvoie 404 pour ces routes. |
| `Auth__Local__AllowRegistration` | Non | `false` désactive l’inscription publique. |
| `Auth__Admin__Email` | Non | E-mail du compte Admin local bootstrapé au démarrage. |
| `Auth__Admin__Password` | Non | Mot de passe du compte Admin local ; fournir avec l’e-mail. |
| `Auth__Oidc__Enabled` | Non | `false` désactive OIDC. |
| `Auth__Oidc__Authority` | Si OIDC | URL de découverte OIDC de l’IdP. |
| `Auth__Oidc__ClientId` | Si OIDC | Identifiant du client confidentiel. |
| `Auth__Oidc__ClientSecret` | Si OIDC | Secret client, uniquement dans l’environnement. |
| `Auth__Oidc__Scopes` | Non | Scopes séparés par des espaces ; défaut `openid profile email`. |
| `Auth__Oidc__GroupsClaim` | Non | Claim de groupes, défaut `groups`. |
| `Auth__Oidc__AdminGroup` | Si rôle Admin OIDC | Valeur de groupe qui donne le rôle `Admin`. |
| `Auth__Oidc__DisplayName` | Non | Libellé du bouton OIDC. |
| `Auth__AllowedRedirectUris` | Si OIDC | Liste exacte séparée par `;`, par exemple `https://tracker.example/auth.html;owtracker://auth`. |
| `App__PublicUrl` | Si OIDC derrière proxy | URL publique du front ; l’API ajoute `/api/auth/oidc/signin-oidc` pour le callback IdP. |
| `DataProtection__KeyRingPath` | Compose | Chemin du key ring ASP.NET ; Compose le monte sur le volume `data_protection_keys`. |
| `API_BASE_URL` | Non | URL de l’API côté Flutter ; la fournir avec `--dart-define=API_BASE_URL=...`. Compose utilise `/api` et nginx proxifie la requête. |
| `POSTGRES_DB` | Compose | Nom de la base créée par PostgreSQL. |
| `POSTGRES_USER` | Compose | Utilisateur PostgreSQL. |
| `POSTGRES_PASSWORD` | Compose | Mot de passe PostgreSQL. |
| `FRONT_PORT` | Compose | Port publié par nginx, défaut `8080`. |
| `API_PORT` | Compose de développement | Port local de l’API, défaut `8080`. |
| `ASPNETCORE_ENVIRONMENT` | Compose | Environnement ASP.NET, défaut `Production`. |

Pour une liste d’URI configurée comme clés hiérarchiques, ASP.NET accepte aussi `Auth__AllowedRedirectUris__0`, `Auth__AllowedRedirectUris__1`, etc.

## Bootstrap Admin

Au premier démarrage, l’API crée toujours le rôle `Admin`. Si le login local est actif et que `Auth__Admin__Email` et `Auth__Admin__Password` sont fournis, elle crée ce compte s’il n’existe pas et lui attribue le rôle. Les mots de passe existants ne sont jamais remplacés au redémarrage.

Si les deux variables bootstrap sont absentes, aucun compte local n’est créé. Si une seule des deux est renseignée, le démarrage échoue avec une erreur de configuration explicite.

## OIDC avec Authentik

1. Créer un fournisseur OAuth2/OpenID avec Authorization Code et un client confidentiel.
2. Déclarer comme redirect URI IdP `https://tracker.example/api/auth/oidc/signin-oidc`.
3. Envoyer un claim de groupes, par exemple `groups`, et y inclure `overwatch-admins` pour les administrateurs.
4. Configurer les variables suivantes dans `.env` :

```dotenv
Auth__Oidc__Enabled=true
Auth__Oidc__Authority=https://auth.example/application/o/overwatch/
Auth__Oidc__ClientId=overwatch-tracker
Auth__Oidc__ClientSecret=<secret>
Auth__Oidc__Scopes=openid profile email groups
Auth__Oidc__GroupsClaim=groups
Auth__Oidc__AdminGroup=overwatch-admins
Auth__Oidc__DisplayName=Authentik
App__PublicUrl=https://tracker.example
Auth__AllowedRedirectUris=https://tracker.example/auth.html;owtracker://auth
```

## OIDC avec Keycloak

Utiliser le realm comme `Authority`, un client de type confidentiel, le flux Authorization Code et `https://tracker.example/api/auth/oidc/signin-oidc` comme redirect URI. Mapper les groupes dans le claim `groups`, puis renseigner l’URL du realm, le secret, `Auth__Oidc__AdminGroup` et la whitelist comme dans l’exemple Authentik.

Le retour vers Flutter ne transporte qu’un code à usage unique, valide 60 secondes. Les JWT sont renvoyés par `POST /api/auth/exchange`, jamais dans l’URL.

## Rider et Swagger local

`OverwatchTracker.Api/Properties/launchSettings.json` fournit le profil Rider/.NET `OverwatchTracker.Api` : il cible `http://localhost:5000`, active `OpenApi__Enabled` et ouvre l’interface Swagger. Swagger UI utilise le générateur OpenAPI ASP.NET Core existant, propose le schéma `Bearer` pour les opérations authentifiées et reste absent lorsque `OpenApi__Enabled=false`.

Les configurations Rider partagées incluent `.run/Flutter Web (local API).run.xml`, qui lance Flutter Web sur le port `5001` avec `API_BASE_URL=http://localhost:5000/api`. Le profil API autorise ces deux origines locales via CORS. Pour les secrets locaux, renseigner `ConnectionStrings:TrackerDB` et `Auth:Jwt:SigningKey` dans User Secrets du projet `OverwatchTracker.Api` ; ne pas ajouter de credentials à `launchSettings.json` ou `.run/`.

La configuration Docker de `.env.example` désactive Swagger par défaut. Swagger expose le contrat de l’API et permet d’envoyer des requêtes, y compris des opérations d’écriture : ne l’activer que sur un environnement de développement ou un réseau privé de confiance.

Pour générer les modèles Dart, voir `docs/api-contracts.md`. Le Compose de développement active OpenAPI pour le watcher ; le Compose de production ne démarre pas le watcher et garde OpenAPI désactivé par défaut.