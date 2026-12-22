# Déploiement

## Docker Compose

Après configuration de `.env` :

```sh
docker compose up --build -d
docker compose ps
docker compose logs -f api
```

Le service PostgreSQL utilise l’image `postgres:17-alpine`, un volume nommé et un healthcheck `pg_isready`. L’API attend que la base soit saine, applique les migrations et le seed au démarrage, puis sert HTTP sur le port conteneur `8080`. L’image API est multi-stage et s’exécute sous l’utilisateur non-root fourni par l’image ASP.NET. Le key ring ASP.NET Data Protection utilisé par le cookie OIDC est conservé dans le volume `data_protection_keys`.

Le front est compilé avec Flutter dans une image de build puis servi par nginx. nginx relaie `/api/` vers l’API ; le navigateur et l’API utilisent donc la même origine. `config.json` est écrit par l’entrypoint à partir de `API_BASE_URL`, sans reconstruire l’application pour changer la cible API.

L’application Web est publiée sur `FRONT_PORT` (8080 par défaut). Le port PostgreSQL n’est pas publié sur l’hôte par défaut ; seul l’API du réseau Compose s’y connecte.

## Reverse proxy HTTPS

Pour une exposition publique, placer un proxy TLS devant le service front et conserver le routage `/api/` vers nginx. Configurer `App__PublicUrl` avec l’URL publique HTTPS ; l’API utilisera cette origine pour le callback OIDC IdP (`/api/auth/oidc/signin-oidc`). Ajouter les URL de retour Flutter autorisées dans `Auth__AllowedRedirectUris`.

Ne publiez pas directement PostgreSQL. Protégez `.env`, utilisez des secrets uniques et désactivez l’inscription publique si elle n’est pas nécessaire. `Auth__Jwt__SigningKey`, `POSTGRES_PASSWORD` et `Auth__Oidc__ClientSecret` ne doivent pas apparaître dans les images ni dans le dépôt.

## Persistance et sauvegarde

`docker compose down` conserve les volumes PostgreSQL et Data Protection. Ne pas utiliser `docker compose down -v` sauf pour supprimer explicitement ces données.

Exemple de sauvegarde :

```sh
docker compose exec -T postgres sh -c 'pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB"' > overwatch_tracker.sql
```

Les migrations sont appliquées automatiquement lorsque `Database__AutoMigrate=true`. Pour les environnements où les migrations sont gérées séparément, mettre cette variable à `false` après avoir appliqué les migrations.

## Vérification de santé

- `GET /health` sur le conteneur API vérifie que l’hôte répond.
- `GET /api/auth/config` est anonyme et expose les méthodes de connexion activées.
- `GET /api/modes` requiert un JWT ; se connecter via `/api/auth/login` ou OIDC avant de vérifier le catalogue.
- La page `/` doit être servie par nginx et les requêtes `/api/*` doivent être relayées à l’API.

Dans un environnement sans plugin `docker compose`, les deux images peuvent être construites séparément avec leurs Dockerfiles ; le smoke test doit alors démarrer PostgreSQL, API et front sur un réseau Docker commun.