---
name: rename-project
description: Rename this starter into a new app - Dart package name and imports, display names (English and Arabic), Android applicationId, namespace and Kotlin package, iOS bundle id - and verify the build.
argument-hint: <package_name> "<English name>" "<Arabic name>" <com.company.app>
disable-model-invocation: true
---

# Rename to: $ARGUMENTS

Needed: package name (snake_case, e.g. `acme_shop`), English display name,
Arabic display name, application id (reverse domain, e.g. `com.acme.shop`).
Ask for anything missing before changing files.

1. `pubspec.yaml`: `name`, `description`.
2. Imports: replace `package:flutter_starter/` with `package:<new>/` in
   `lib/` and `test/`, then `make get` and
   `dart fix --apply --code=directives_ordering` (the new name sorts
   differently). `grep -rn "package:flutter_starter" lib test` must return
   nothing. The tools in `tool/` read the name from `pubspec.yaml`.
3. Display names: `appTitle` in `app_en.arb` and `app_ar.arb`;
   `android/app/src/main/res/values/strings.xml` and `values-ar/strings.xml`;
   `CFBundleDisplayName` and `CFBundleName` in `ios/Runner/Info.plist`.
4. Android: `namespace` and `applicationId` in
   `android/app/build.gradle.kts`; move
   `android/app/src/main/kotlin/com/example/flutter_starter/MainActivity.kt`
   to the new package folders and update its `package` line.
5. iOS: every `PRODUCT_BUNDLE_IDENTIFIER` in
   `ios/Runner.xcodeproj/project.pbxproj` (Runner, and RunnerTests with its
   `.RunnerTests` suffix).
6. `README.md` title and introduction.
7. `make clean`, `make gen`, `make check`, then
   `flutter --no-version-check build apk --debug --dart-define-from-file=env/dev.json`.
8. Report every file changed and `grep -rn "flutter_starter\|com.example" .`
   leftovers (outside build/ and .dart_tool/), if any.
