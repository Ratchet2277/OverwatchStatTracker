# Administration

L’espace admin se trouve dans l’application Flutter à `/admin`. Le routeur vérifie le claim de rôle `Admin` du JWT ; l’API applique également `[Authorize(Roles = "Admin")]` à toutes les routes `/api/admin/*`. Un utilisateur non administrateur reçoit 403.

## Catalogue

Les onglets Heroes, Maps et Modes proposent listes, formulaires de création/édition et suppression. Les héros ont un rôle, un sous-rôle facultatif et une URL ou un chemin d’asset d’image. Les cartes ont un type, y compris `PayloadRace` pour les cartes Stadium. Les modes définissent taille d’équipe, files autorisées, système de rang, ordre d’affichage et état actif.

Les suppressions d’un héros ou d’une carte déjà référencés par une partie sont refusées afin de préserver l’historique. Un mode qui possède déjà des saisons ne peut pas être supprimé.

## Création rapide d’un groupe de saison

1. Ouvrir **Season groups** puis **New season group**.
2. Le formulaire appelle `GET /api/admin/season-groups/draft`. Il crée un onglet par mode actif et précharge les pools de la saison commencée la plus récemment pour chaque mode.
3. Renseigner le nom, le numéro et la date de début du groupe.
4. Pour chaque mode, conserver ou décocher **Include**. Les héros et les cartes sont précochés ; chaque élément peut être retiré ou réajouté, avec les commandes Select all/Clear.
5. Valider. Le front envoie `POST /api/admin/season-groups` avec les modes inclus et leurs pools. Les modes décochés ne créent pas de saison.

Si aucun historique de saison n’existe pour un mode, son pool de brouillon est vide et doit être renseigné avant validation si nécessaire.

## Mise à jour des pools

Déplier un groupe puis choisir **Edit pools** pour une saison. Le formulaire charge `GET /api/seasons/{id}` et envoie les nouvelles listes `heroIds`/`mapIds` avec `PUT /api/admin/seasons/{id}/pools`.

## Ajout d’un héros ou d’une carte

Dans le formulaire de création, les saisons courantes de tous les modes sont précochées. Le champ `attachToSeasonIds` permet de désélectionner des modes ou de choisir une autre combinaison. Une création rapide ajoute l’élément au catalogue et aux pools des saisons sélectionnées sans modifier les autres éléments du pool.

Les slugs sont des identifiants stables en minuscules ASCII, chiffres et traits d’union. Les images ne sont pas téléversées : fournir une URL ou un chemin d’asset.

## Attribution du rôle Admin

- **Login local** : `AUTH_ADMIN_EMAIL` et `AUTH_ADMIN_PASSWORD` créent le compte initial au démarrage si nécessaire dans la configuration Compose `.env`.
- **OIDC** : `AUTH_OIDC_GROUPS_CLAIM` désigne le claim de groupes et `AUTH_OIDC_ADMIN_GROUP` le groupe autorisé. À chaque callback, l’API ajoute ou retire le rôle `Admin` pour refléter l’appartenance au groupe.