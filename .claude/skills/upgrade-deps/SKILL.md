---
name: upgrade-deps
description: Upgrade the project's packages, and the Flutter SDK only with explicit approval, one step at a time, keeping make check green and the Android/iOS templates current.
argument-hint: "[package names | all | sdk]"
disable-model-invocation: true
---

# Upgrade: $ARGUMENTS

Ground rules
- Never upgrade the global Flutter SDK, Android SDK, Gradle JDK or Xcode
  without the user's explicit approval: they affect every project on the
  machine.
- Work on a branch; one logical upgrade per commit; `make check` green
  before starting and after every step.

## Packages

1. Baseline: `flutter --no-version-check --version`, then `make check`.
2. `make outdated`. Split into: upgradable within constraints, and major
   versions (Latest > Resolvable).
3. Within constraints: `flutter --no-version-check pub upgrade`,
   `make gen`, `make check`.
4. Majors, one package at a time: read its changelog on pub.dev for
   breaking changes, raise the constraint in `pubspec.yaml`, `make get`,
   fix the code, `make gen`, `make check`.
5. A package blocked by the SDK version stays where it is: record it (for
   example "freezed 4.0.3 needs a newer Dart") instead of using overrides.

## Flutter SDK (only after approval)

1. `flutter upgrade` (or switch channel), then `make clean` and `make gen`.
2. Raise `environment` in `pubspec.yaml` (`sdk`, `flutter`) to the new
   minimums, then do the package steps above.
3. Refresh platform templates: `flutter create --org com.example
   --project-name flutter_starter <tmp>/fresh`, diff `android/` and `ios/`
   build files against ours (Gradle wrapper, AGP, Kotlin, settings.gradle.kts,
   gradle.properties, Podfile, project.pbxproj build settings) and port the
   changes. Keep ours: signing in `build.gradle.kts`, `strings.xml`,
   `INTERNET` permission, `CFBundleLocalizations`.
4. Verify: `make check` and
   `flutter --no-version-check build apk --debug --dart-define-from-file=env/dev.json`.

## Report

Versions before and after, breaking changes handled (with files), anything
left blocked and why.

Notes for this codebase: Material comes from the `material_ui` package
(`package:material_ui/material_ui.dart`); `flutter_localizations` stays
because the gen-l10n output imports it. build_runner 2.16+ ignores
`--delete-conflicting-outputs`.
