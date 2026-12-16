import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/di/service_locator.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/settings/app_language.dart';
import 'package:flutter_starter/core/settings/app_settings_cubit.dart';
import 'package:flutter_starter/core/settings/app_settings_state.dart';
import 'package:flutter_starter/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The root widget: router, theme and language. Rebuilds only when the user
/// changes the theme or the language.
class App extends StatelessWidget {
  const App({this.languageOverride, this.themeOverride, super.key});

  /// For a development tool around the app (Device Preview,
  /// `/add-device-preview`): the language of the device it simulates.
  /// Null, or a null result, keeps the user's choice.
  final AppLanguage? Function(BuildContext context)? languageOverride;

  /// For a development tool around the app: adjusts each theme to the
  /// device it simulates (platform, density).
  final ThemeData Function(BuildContext context, ThemeData theme)?
  themeOverride;

  /// System font sizes are honored up to 200% (WCAG 1.4.4); layouts are
  /// built and tested to stay usable at that size.
  static const double _minTextScale = 0.85;
  static const double _maxTextScale = 2;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<AppSettingsCubit>(),
      child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
        builder: (context, settings) {
          final language = languageOverride?.call(context) ?? settings.language;
          ThemeData adjust(ThemeData theme) =>
              themeOverride?.call(context, theme) ?? theme;
          return MaterialApp.router(
            routerConfig: sl<GoRouter>(),
            onGenerateTitle: (context) => context.l10n.appTitle,
            debugShowCheckedModeBanner: false,
            theme: adjust(AppTheme.light(language)),
            darkTheme: adjust(AppTheme.dark(language)),
            themeMode: ThemeMode.values.byName(settings.themeMode.name),
            locale: Locale(language.code),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              minScaleFactor: _minTextScale,
              maxScaleFactor: _maxTextScale,
              child: child ?? const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }
}
