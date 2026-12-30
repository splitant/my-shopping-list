# Mes courses

Application Flutter (Android, iOS, Linux, macOS, Windows) pour gérer ses listes
de courses. Tout est stocké localement, sans compte ni connexion.

## Fonctionnalités

- Plusieurs listes, chacune avec un titre et ses magasins (champ autocomplete),
  modifiables après la création.
- Ajout rapide d'éléments, avec suggestion des saisies passées qui commencent
  par le même texte.
- Pas de doublon dans une liste : casse, accents et espaces superflus sont
  ignorés, et un message prévient que l'élément est déjà présent.
- Éléments à cocher / décocher ; les cochés passent en bas de la liste.

## Tester l'application

### Version déjà compilée

Les versions compilées se trouvent dans `build/`, qui n'est pas versionné : après
un clone, générez-les d'abord (voir [Développement](#développement)).

**Linux**

```sh
./build/linux/x64/release/bundle/my_shopping_list
```

Si une bibliothèque GTK manque : `sudo apt install libgtk-3-0` (ou
`libgtk-3-0t64` sur les Ubuntu récents).

**Android** : copier `build/app/outputs/flutter-apk/app-release.apk` sur le
téléphone, l'ouvrir et autoriser l'installation depuis une source inconnue. Ou,
par USB avec `adb` et le débogage USB activé :

```sh
adb install build/app/outputs/flutter-apk/app-release.apk
```

### À vérifier

- Ajouter « Lait », puis « lait » : le doublon est refusé avec un message.
- Créer une deuxième liste et taper « la » : « Lait » est suggéré.
- Fermer et rouvrir l'application : tout est conservé.

## Développement

Prérequis : [Flutter](https://docs.flutter.dev/get-started/install) 3.50 ou plus
récent (Dart ≥ 3.14.4), par exemple avec `sudo snap install flutter --classic`.
Pour Android, il faut aussi le SDK Android (fourni par Android Studio).

```sh
make deps-linux        # Debian/Ubuntu, une seule fois : paquets de compilation
make setup             # dépendances Dart
make run               # lance sur Linux
make devices           # liste les appareils
make run DEVICE=<id>   # lance sur un autre appareil
```

Pendant `make run`, `r` recharge l'application après une modification et `q`
quitte.

`make` seul liste toutes les commandes (`check`, `build-linux`, `build-apk`…).

| Commande          | Résultat                                      |
| ----------------- | --------------------------------------------- |
| `make build-linux`| `build/linux/x64/release/bundle/`             |
| `make build-apk`  | `build/app/outputs/flutter-apk/app-release.apk` |

L'APK est signé avec la clé de debug : il s'installe à la main, mais une
[clé de signature](https://docs.flutter.dev/deployment/android#sign-the-app) est
nécessaire pour le Play Store. macOS et iOS se compilent depuis un Mac, Windows
depuis Windows.

## Mettre à jour les magasins

Le catalogue est `french_grocery_chains.json`, à la racine. Il est embarqué dans
l'application et relu à chaque démarrage : une nouvelle version de l'application
met donc à jour les magasins toute seule.

1. Modifier ou remplacer `french_grocery_chains.json`. Seul `name` est
   obligatoire ; `category`, `website` et `logo` ne sont pas utilisés.
2. Pour chaque nouvelle enseigne, ajouter un logo carré (256×256 conseillé) dans
   `assets/logos/<identifiant>.png`. L'identifiant est le nom en minuscules, sans
   accents, avec des tirets : « La Vie Claire » → `la-vie-claire.png`.
3. Lancer `make test`, qui signale les logos manquants.

- **Renommer** une enseigne : ajouter `"id": "<ancien-identifiant>"` à son entrée
  pour que les listes existantes restent associées.
- **Retirer** une enseigne : elle n'est plus proposée, mais reste affichée dans
  les listes qui l'utilisent.

## Données

Un seul fichier, `data.json`, dans le dossier de données de l'application (sous
Linux : `~/.local/share/fr.splitant.my_shopping_list/`).

## Licence

Copyright © 2026 splitant

Ce programme est un logiciel libre, distribué selon les termes de la
[GNU General Public License v3.0](LICENSE) ou, à votre choix, de toute version
ultérieure (`GPL-3.0-or-later`). Il est fourni sans aucune garantie.

Les noms et logos des enseignes (`assets/logos/`) ne sont pas couverts par cette
licence : ils restent la propriété de leurs détenteurs respectifs.
