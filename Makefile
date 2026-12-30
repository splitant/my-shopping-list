FLUTTER ?= flutter
DART    ?= dart
# Appareil cible de `make run` (voir `make devices`)
DEVICE  ?= linux

.DEFAULT_GOAL := help

.PHONY: help setup deps-linux devices run test analyze format format-check check \
        build-linux build-windows build-macos build-apk build-appbundle build-ios clean

help: ## Affiche cette aide
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

setup: ## Installe les dépendances Dart
	$(FLUTTER) pub get

deps-linux: ## Installe les paquets système pour compiler sous Debian/Ubuntu (sudo)
	sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev lld llvm

devices: ## Liste les appareils disponibles
	$(FLUTTER) devices

run: ## Lance l'application (DEVICE=linux par défaut)
	$(FLUTTER) run -d $(DEVICE)

test: ## Lance les tests
	$(FLUTTER) test

analyze: ## Analyse statique
	$(FLUTTER) analyze

format: ## Formate le code
	$(DART) format lib test

format-check: ## Vérifie le formatage sans modifier les fichiers
	$(DART) format --output=none --set-exit-if-changed lib test

check: format-check analyze test ## Formatage + analyse + tests

build-linux: ## Compile pour Linux
	$(FLUTTER) build linux --release

build-windows: ## Compile pour Windows (depuis Windows)
	$(FLUTTER) build windows --release

build-macos: ## Compile pour macOS (depuis macOS)
	$(FLUTTER) build macos --release

build-apk: ## Compile un APK Android
	$(FLUTTER) build apk --release

build-appbundle: ## Compile un App Bundle Android (Play Store)
	$(FLUTTER) build appbundle --release

build-ios: ## Compile pour iOS (depuis macOS)
	$(FLUTTER) build ios --release

clean: ## Supprime les fichiers générés
	$(FLUTTER) clean
