import 'package:flutter_starter/core/settings/app_language.dart';
import 'package:flutter_starter/core/settings/app_theme_mode.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings_state.freezed.dart';

@freezed
abstract class AppSettingsState with _$AppSettingsState {
  const factory AppSettingsState({
    required AppThemeMode themeMode,
    required AppLanguage language,
  }) = _AppSettingsState;
}
