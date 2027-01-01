# Mes courses

Flutter application (Android, iOS, Linux, macOS, Windows) for managing your
shopping lists. Everything is stored locally, with no account or connection.
The interface is in French.

## Features

- Several lists, each with a title and its stores (autocomplete field),
  editable after creation.
- Quick item entry, with suggestions from past entries that start with the
  same text.
- No duplicates within a list: case, accents and extra spaces are ignored,
  and a message warns that the item is already present.
- Items can be checked / unchecked; checked ones move to the bottom of the list.

## Trying the application

### Prebuilt version

Built versions are located in `build/`, which is not versioned: after a clone,
generate them first (see [Development](#development)).

**Linux**

```sh
./build/linux/x64/release/bundle/my_shopping_list
```

If a GTK library is missing: `sudo apt install libgtk-3-0` (or
`libgtk-3-0t64` on recent Ubuntu versions).

**Android**: copy `build/app/outputs/flutter-apk/app-release.apk` to the
phone, open it and allow installation from an unknown source. Or, over USB
with `adb` and USB debugging enabled:

```sh
adb install build/app/outputs/flutter-apk/app-release.apk
```

### What to check

- Add "Lait", then "lait": the duplicate is rejected with a message.
- Create a second list and type "la": "Lait" is suggested.
- Close and reopen the application: everything is preserved.

## Development

Prerequisites: [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or
later (Dart ≥ 3.14.4), for example with `sudo snap install flutter --classic`.
For Android, the Android SDK is also required (provided by Android Studio).

```sh
make deps-linux        # Debian/Ubuntu, once only: build packages
make setup             # Dart dependencies
make run               # runs on Linux
make devices           # lists devices
make run DEVICE=<id>   # runs on another device
```

During `make run`, `r` reloads the application after a change and `q`
quits.

`make` on its own lists all commands (`check`, `build-linux`, `build-apk`…).

| Command           | Output                                        |
| ----------------- | --------------------------------------------- |
| `make build-linux`| `build/linux/x64/release/bundle/`             |
| `make build-apk`  | `build/app/outputs/flutter-apk/app-release.apk` |

The APK is signed with the debug key: it can be installed manually, but a
[signing key](https://docs.flutter.dev/deployment/android#sign-the-app) is
required for the Play Store. macOS and iOS are built from a Mac, Windows
from Windows.

## Updating the stores

The catalog is `french_grocery_chains.json`, at the root. It is bundled in the
application and read again at every startup: a new version of the application
therefore updates the stores by itself.

1. Edit or replace `french_grocery_chains.json`. Only `name` is
   required; `category`, `website` and `logo` are not used.
2. For each new chain, add a square logo (256×256 recommended) in
   `assets/logos/<identifier>.png`. The identifier is the name in lowercase,
   without accents, with hyphens: "La Vie Claire" → `la-vie-claire.png`.
3. Run `make test`, which reports missing logos.

- **Renaming** a chain: add `"id": "<old-identifier>"` to its entry so that
  existing lists remain associated with it.
- **Removing** a chain: it is no longer offered, but is still displayed in
  the lists that use it.

## Data

A single file, `data.json`, in the application's data folder (on
Linux: `~/.local/share/fr.splitant.my_shopping_list/`).

## License

Copyright © 2026 splitant

This program is free software, distributed under the terms of the
[GNU General Public License v3.0](LICENSE) or, at your option, any later
version (`GPL-3.0-or-later`). It comes with no warranty whatsoever.

The names and logos of the chains (`assets/logos/`) are not covered by this
license: they remain the property of their respective owners.
