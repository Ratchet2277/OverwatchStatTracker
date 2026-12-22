# OverwatchStatTracker

Suivi personnel des parties classées Overwatch, avec un backend .NET 10, une API REST, une interface Flutter Web et PostgreSQL. Les parties sont saisies manuellement ; le mode sélectionné détermine les saisons, files, cartes, héros et statistiques disponibles.

## Démarrage avec Docker

1. Copier `.env.example` vers `.env`.
2. Remplacer les mots de passe et `Auth__Jwt__SigningKey` par des valeurs uniques. La clé JWT doit contenir au moins 32 octets UTF-8.
3. Vérifier `Auth__Admin__Email` et `Auth__Admin__Password` pour créer le compte Admin local au premier démarrage, ou configurer OIDC.
4. Lancer la pile :

```sh
docker compose up --build
```

L’application Web est servie sur `http://localhost:8080` par défaut. PostgreSQL est créé, migré et seedé par l’API ; le seed ajoute les données manquantes sans écraser les modifications existantes. Les données PostgreSQL sont conservées dans le volume `postgres_data`.

## Développement

### Backend .NET

La solution se trouve dans `OverwatchStatTracker.slnx` et utilise .NET 10. Les migrations sont dans `DAL/Migrations`; la factory design-time lit `ConnectionStrings__TrackerDB`.

```sh
dotnet tool restore
dotnet build OverwatchStatTracker.slnx
dotnet test OverwatchStatTracker.slnx
```

Les tests d’intégration PostgreSQL utilisent Testcontainers et requièrent un daemon Docker disponible. Pour lancer une migration en local, définir `ConnectionStrings__TrackerDB`, puis exécuter `dotnet tool run dotnet-ef -- migrations list --project DAL/DAL.csproj`.

### Flutter Web

Le projet Flutter se trouve dans `front/`. Il utilise `web/config.json` à l’exécution pour l’URL API ; le conteneur nginx le génère depuis `API_BASE_URL`.

```sh
cd front
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Pour un développement local où l’API n’est pas proxifiée par nginx, définir `API_BASE_URL` au build ou au lancement de l’application.

## Fonctionnalités

- Modes 5v5, 6v6 Open Queue et Stadium ; saisons par mode, regroupées par `SeasonGroup`.
- Rang enregistré par palier, division et progression, avec un score dérivé pour les graphiques.
- Historique paginé et statistiques par héros, file, jour, heure et évolution du rang.
- Authentification locale JWT et OIDC côté serveur, activables par variables d’environnement.
- CRUD admin du catalogue, création rapide de groupes de saison et édition des pools.

Voir `docs/architecture.md`, `docs/configuration.md`, `docs/deployment.md` et `docs/admin.md` pour les détails. L’import de parties par captures d’écran reste hors périmètre actuel ; il est décrit dans la section « Évolutions futures » du plan de migration.
