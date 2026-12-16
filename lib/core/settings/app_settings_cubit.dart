import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/safe_emit.dart';
import 'package:flutter_starter/core/settings/app_language.dart';
import 'package:flutter_starter/core/settings/app_settings_state.dart';
import 'package:flutter_starter/core/settings/app_theme_mode.dart';
import 'package:flutter_starter/core/storage/preferences_store.dart';
import 'package:flutter_starter/core/storage/storage_keys.dart';

/// App-wide theme and language, provided above `MaterialApp`.
///
/// The only cubit that talks to a store directly: app-shell preferences have
/// no business rules, so they skip the repository/use-case layers.
class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit(this._preferences) : super(_restore(_preferences));

  final PreferencesStore _preferences;

  Future<void> changeThemeMode(AppThemeMode themeMode) async {
    safeEmit(state.copyWith(themeMode: themeMode));
    await _preferences.write(StorageKeys.themeMode, themeMode.name);
  }

  Future<void> changeLanguage(AppLanguage language) async {
    safeEmit(state.copyWith(language: language));
    await _preferences.write(StorageKeys.language, language.code);
  }

  static AppSettingsState _restore(PreferencesStore preferences) {
    final savedTheme = preferences.read(StorageKeys.themeMode);
    final savedLanguage = preferences.read(StorageKeys.language);
    final deviceLanguage = PlatformDispatcher.instance.locale.languageCode;
    return AppSettingsState(
      themeMode:
          AppThemeMode.values.asNameMap()[savedTheme] ?? AppThemeMode.system,
      language:
          AppLanguage.fromCode(savedLanguage) ??
          AppLanguage.fromCode(deviceLanguage) ??
          AppLanguage.fallback,
    );
  }
}
