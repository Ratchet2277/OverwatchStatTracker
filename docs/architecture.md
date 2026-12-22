# Architecture

## Vue d’ensemble

```mermaid
graph LR
  Web[Flutter Web] -->|HTTPS| Nginx[nginx]
  Mobile[Flutter mobile] -->|Bearer JWT| API[OverwatchTracker.Api]
  Nginx -->|/api proxy| API
  API --> Business --> Repository --> DAL
  DAL --> PostgreSQL
  API -->|OIDC code flow| IdP[Fournisseur OIDC]
  API -->|Migrate + Seed au démarrage| DAL
```

Le navigateur utilise le proxy nginx pour appeler l’API sur la même origine. L’application Flutter conserve le mode sélectionné et la saison correspondante localement. Le backend émet ses propres JWT pour le login classique comme après OIDC.

## Projets .NET

- `DomainModel` contient les entités, types et règles du rang.
- `DAL` contient `TrackerContext`, sa factory design-time, les migrations PostgreSQL et les fichiers JSON embarqués du seed.
- `Repository` / `Repository.Contracts` isolent l’accès aux données et les lectures explicites des pools.
- `Business` / `Business.Contracts` appliquent les règles de validation, le filtrage par utilisateur/saison et le mapping vers DTO.
- `Dto` définit des contrats HTTP neutres, indépendants de Flutter et des bibliothèques de graphiques.
- `OverwatchTracker.Api` héberge les contrôleurs, Identity, JWT, OIDC et l’initialisation de la base.
- `tests/Business.Tests` vérifie le score et les bornes du rang ; `tests/Api.Tests` utilise PostgreSQL via Testcontainers.

Le lazy-loading EF est désactivé. Les repositories chargent explicitement les navigations nécessaires et l’API ne sérialise jamais directement les entités EF.

## Modèle saisonnier

Un `SeasonGroup` regroupe une `Season` par `GameMode`. Chaque saison conserve ses propres pools de héros et de cartes. La saison courante d’un mode est celle dont `StartDate` est la plus récente sans dépasser la date actuelle ; l’absence de saison produit un 404 plutôt qu’une exception.

Le seed initial correspond à la Saison 6 (2026), « Chasing Shadows », démarrée le 8 décembre 2026. Il contient 55 héros jusqu’à Hudson, 31 cartes compétitives sans Assault et 9 cartes Stadium, dont les cartes Payload Race. Les pools 5v5 et 6v6 utilisent les héros et cartes compétitifs ; Stadium utilise ses héros et cartes éligibles. Le seed n’écrase jamais un élément existant.

## Rang

Le rang est stocké comme un type possédé EF (`Tier`, `Division`, `Progress`). Les systèmes Standard et Stadium ont des bornes différentes, vérifiées par la logique métier. `Rank.Score` produit un nombre dérivé utilisé pour les séries d’évolution et les moyennes de progression.

## API

Les routes sont préfixées par `/api`. Les routes joueur requièrent un JWT ; `/api/auth/*` est anonyme, sauf `/api/auth/me`.

- `auth`: configuration, register/login, refresh/logout, échange OIDC et identité courante.
- `modes` / `seasons`: catalogue, saisons par mode, saison courante et pools.
- `games`: CRUD paginé, limité à l’utilisateur du JWT et validé par file/pools.
- `stats`: taux de victoire, évolution du rang et progression moyenne.
- `squad-members`: suggestions de groupe limitées à l’utilisateur.
- `admin`: CRUD du catalogue, création rapide de groupes et édition des pools ; rôle `Admin` obligatoire.

Les réponses d’erreur utilisent `ProblemDetails`. Les valeurs d’énumération sont transmises comme chaînes JSON.

## Authentification OIDC

L’API échange le code OIDC côté serveur, associe le fournisseur via `AspNetUserLogins`, synchronise le rôle `Admin` à partir du claim de groupes puis redirige vers une URI autorisée avec un code temporaire. Flutter échange ce code contre les JWT de l’application ; aucun jeton n’est placé dans une URL.

L’import d’une partie par captures d’écran n’est pas inclus dans le périmètre actuel. Les identifiants stables, portraits, rang structuré et formulaire brouillon laissent cette évolution possible.