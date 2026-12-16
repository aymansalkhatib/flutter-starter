import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/settings/app_language.dart';
import 'package:flutter_starter/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

extension PumpApp on WidgetTester {
  /// Pumps [widget] with the app's theme and localizations, as `App` does.
  /// Wrap screen parts in a `BlocProvider.value` with a mock cubit first.
  Future<void> pumpApp(
    Widget widget, {
    AppLanguage language = AppLanguage.english,
  }) {
    return pumpWidget(
      MaterialApp(
        theme: AppTheme.light(language),
        locale: Locale(language.code),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: widget,
      ),
    );
  }
}
