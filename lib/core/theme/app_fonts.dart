import 'package:flutter_starter/core/settings/app_language.dart';

/// Font families declared in pubspec.yaml: one per script.
abstract final class AppFonts {
  static const String arabic = 'Almarai';
  static const String latin = 'OpenSans';

  static String forLanguage(AppLanguage language) => switch (language) {
    AppLanguage.arabic => arabic,
    AppLanguage.english => latin,
  };

  /// The other script's family, for text in that script (an Arabic name in
  /// the English UI, an English brand in the Arabic UI): it keeps the
  /// app's fonts instead of whatever the device falls back to.
  static List<String> fallbackFor(AppLanguage language) => switch (language) {
    AppLanguage.arabic => const [latin],
    AppLanguage.english => const [arabic],
  };
}
