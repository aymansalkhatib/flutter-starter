import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/settings/app_language.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppLanguage and the ARB files list the same languages', () {
    final appLanguages = AppLanguage.values.map((l) => l.code).toSet();
    final arbLanguages = AppLocalizations.supportedLocales
        .map((locale) => locale.languageCode)
        .toSet();

    expect(appLanguages, arbLanguages);
  });

  test('fromCode finds a language by code', () {
    expect(AppLanguage.fromCode('ar'), AppLanguage.arabic);
    expect(AppLanguage.fromCode('xx'), isNull);
    expect(AppLanguage.fromCode(null), isNull);
  });
}
