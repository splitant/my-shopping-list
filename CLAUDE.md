# CLAUDE.md

Application Flutter de listes de courses (desktop + mobile), hors ligne.
Interface, commentaires et documentation en français ; identifiants en anglais.

## Commandes

- `make check` : formatage, analyse et tests. À lancer avant de conclure.
- `flutter test test/app_state_test.dart` : un seul fichier de tests.
- `make run DEVICE=linux`, `make build-linux`, `make build-apk`.

## Architecture

- `lib/data/app_state.dart` : `AppState` (`ChangeNotifier`), toutes les règles
  métier. Les widgets ne modifient les données que par ses méthodes.
- `lib/data/storage.dart` : interface `Storage` et `FileStorage` (un fichier JSON,
  écritures sérialisées et atomiques). Les tests utilisent `MemoryStorage`
  (`test/helpers.dart`).
- `lib/models/` : classes immuables avec `copyWith` / `toJson` / `fromJson`.
- `lib/utils/text.dart` : `normalize` (comparaisons) et `slugify` (identifiants).
- `lib/pages/`, `lib/widgets/` : interface.

Pas de bibliothèque de gestion d'état : `AppState` est passé par constructeur et
écouté avec `ListenableBuilder`.

## Règles à respecter

- Importer Material depuis `package:material_ui/material_ui.dart`, pas depuis
  `package:flutter/material.dart`.
- Doublons, suggestions et recherche de magasins comparent toujours via
  `normalize`. Un élément coché compte comme déjà présent.
- Entrée ajoute le texte saisi, jamais la suggestion affichée (« Lait » ne doit
  pas devenir « Lait de coco »).
- L'historique des suggestions survit à la suppression des éléments et listes.
- Tout changement du format sauvegardé doit rester compatible avec les fichiers
  existants : champs optionnels avec valeur par défaut dans `fromJson`.

## Catalogue des magasins

`french_grocery_chains.json` (racine) est la source de vérité, embarquée comme
asset et fusionnée dans `AppState.load` à chaque démarrage. L'identifiant vaut
`slugify(name)` sauf champ `id` explicite ; le logo est
`assets/logos/<id>.png` (le champ `logo` du JSON, une URL de favicon, est ignoré).
Ne jamais changer l'identifiant d'une enseigne : les listes sauvegardées le
référencent. Procédure de mise à jour : voir le README.
