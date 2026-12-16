---
name: add-language
description: Add a UI language to the app - ARB file with correct plural forms, AppLanguage value, endonym label in settings, font for its script, Android and iOS locale lists - and verify with the tests.
argument-hint: <language_code> [language name]
---

# Add language: $ARGUMENTS

1. `lib/core/l10n/arb/app_<code>.arb`: every key of `app_en.arb`, translated,
   with `"@@locale": "<code>"`. Keep placeholders identical; use the CLDR
   plural categories of that language (Arabic: `=0 =1 =2 few many other`).
2. `lib/core/settings/app_language.dart`: add the enum value with its code.
3. Settings label: add `settingsLanguage<Name>` to every ARB file with the
   language's own name (endonym), and map it in
   `settings_language_section.dart` (`_label`).
4. Font: if Almarai/OpenSans do not cover the script, add the family under
   `assets/fonts/`, declare it in `pubspec.yaml` and map it in
   `AppFonts.forLanguage`.
5. Platforms: `android/app/src/main/res/values-<code>/strings.xml` with
   `app_name`; add `<code>` to `CFBundleLocalizations` in
   `ios/Runner/Info.plist`.
6. Right-to-left scripts need no layout work (geometry is directional);
   still open one screen in the new language and look.
7. `make gen` and `make check`. `test/core/settings/app_language_test.dart`
   fails until the enum and the ARB files match.
