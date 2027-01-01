# CLAUDE.md

Flutter shopping list application (desktop + mobile), offline.
Interface and comments in French; documentation and identifiers in English.

## Commands

- `make check`: formatting, analysis and tests. Run it before concluding.
- `flutter test test/app_state_test.dart`: a single test file.
- `make run DEVICE=linux`, `make build-linux`, `make build-apk`.

## Architecture

- `lib/data/app_state.dart`: `AppState` (`ChangeNotifier`), all the business
  rules. Widgets only modify data through its methods.
- `lib/data/storage.dart`: `Storage` interface and `FileStorage` (a JSON file,
  serialized and atomic writes). Tests use `MemoryStorage`
  (`test/helpers.dart`).
- `lib/models/`: immutable classes with `copyWith` / `toJson` / `fromJson`.
- `lib/utils/text.dart`: `normalize` (comparisons) and `slugify` (identifiers).
- `lib/pages/`, `lib/widgets/`: interface.

No state management library: `AppState` is passed through constructors and
listened to with `ListenableBuilder`.

## Rules to follow

- Import Material from `package:material_ui/material_ui.dart`, not from
  `package:flutter/material.dart`.
- Duplicates, suggestions and store search always compare through
  `normalize`. A checked item counts as already present.
- Enter adds the typed text, never the displayed suggestion ("Lait" must not
  become "Lait de coco").
- The suggestion history survives the deletion of items and lists.
- Any change to the saved format must remain compatible with existing
  files: optional fields with a default value in `fromJson`.

## Store catalog

`french_grocery_chains.json` (root) is the source of truth, bundled as an
asset and merged in `AppState.load` at every startup. The identifier is
`slugify(name)` unless there is an explicit `id` field; the logo is
`assets/logos/<id>.png` (the JSON `logo` field, a favicon URL, is ignored).
Never change a chain's identifier: saved lists reference it.
Update procedure: see the README.
