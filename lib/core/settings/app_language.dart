/// Languages the app ships. Must match the ARB files in core/l10n/arb
/// (a test checks it).
enum AppLanguage {
  english('en'),
  arabic('ar');

  const AppLanguage(this.code);

  final String code;

  static const AppLanguage fallback = AppLanguage.english;

  static AppLanguage? fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }
}
