# One entry point for every project command (humans, CI and Claude Code).
# Windows without make: run the command on the right of each target directly.

ENV ?= dev
# The version check contacts GitHub on every call; skip it for speed and
# for offline or slow networks. Override with `make <target> FLUTTER=flutter`.
FLUTTER ?= flutter --no-version-check

.PHONY: help setup get gen watch l10n assets format format-check analyze test e2e structure check feature screen integrate icons splash outdated run build-apk build-aab build-ios clean

help: ## List the available targets
	@grep -E '^[a-z0-9-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "}; {printf "  make %-14s %s\n", $$1, $$2}'

setup: get gen ## First run after cloning: fetch packages and generate code

get: ## Fetch packages
	$(FLUTTER) pub get

gen: l10n assets ## Regenerate l10n, asset constants, freezed, json and typed-route code
	dart run build_runner build

watch: ## Keep build_runner running while you code
	dart run build_runner watch

l10n: ## Regenerate AppLocalizations from the ARB files
	$(FLUTTER) gen-l10n

assets: ## Regenerate lib/core/theme/app_assets.dart from assets/ (AppImages, AppIcons...)
	dart tool/assets.dart

format: ## Format all Dart code
	dart format lib test tool

format-check: ## Fail if any Dart file is not formatted
	dart format --output=none --set-exit-if-changed lib test tool

analyze: ## Static analysis; infos and warnings are failures
	$(FLUTTER) analyze --fatal-infos --fatal-warnings

test: ## Run unit and widget tests
	$(FLUTTER) test

e2e: ## End-to-end test on a running emulator/device (real backend), screenshots in build/screenshots/
	$(FLUTTER) drive --driver=test_driver/integration_test.dart --target=integration_test/app_smoke_test.dart --dart-define-from-file=env/dev.json

structure: ## Enforce folder, naming, screen-anatomy and import rules
	dart tool/check_structure.dart

check: format-check analyze structure test ## Definition of done: run before every commit

feature: ## Scaffold a feature: make feature name=orders entity=Order
	@test -n "$(name)" -a -n "$(entity)" || { echo "Usage: make feature name=orders entity=Order"; exit 2; }
	dart tool/scaffold.dart feature $(name) --entity $(entity)

screen: ## Scaffold a screen: make screen feature=orders name=order_details [kind=bloc]
	@test -n "$(feature)" -a -n "$(name)" || { echo "Usage: make screen feature=orders name=order_details [kind=bloc]"; exit 2; }
	dart tool/scaffold.dart screen $(feature) $(name) $(if $(filter bloc,$(kind)),--bloc,)

integrate: ## Install an integration: make integrate name=push-notifications (no name: list)
	dart tool/integrate.dart $(if $(name),$(name),list)

icons: ## Regenerate app icons from assets/branding (flutter_launcher_icons.yaml)
	dart run flutter_launcher_icons

splash: ## Regenerate the native launch screen (flutter_native_splash.yaml)
	dart run flutter_native_splash:create

outdated: ## Show packages with newer versions
	$(FLUTTER) pub outdated

run: ## Run the app: make run ENV=dev|prod
	$(FLUTTER) run --dart-define-from-file=env/$(ENV).json

build-apk: ## Release APK (env/prod.json), obfuscated
	$(FLUTTER) build apk --release --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols

build-aab: ## Release App Bundle for Google Play (env/prod.json), obfuscated
	$(FLUTTER) build appbundle --release --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols

build-ios: ## Release iOS archive (macOS only, env/prod.json), obfuscated
	$(FLUTTER) build ipa --release --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols

clean: ## Remove build outputs and fetch packages again
	$(FLUTTER) clean && $(FLUTTER) pub get
