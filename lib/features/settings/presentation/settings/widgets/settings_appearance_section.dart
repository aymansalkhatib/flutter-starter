import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/settings/app_settings_cubit.dart';
import 'package:flutter_starter/core/settings/app_settings_state.dart';
import 'package:flutter_starter/core/settings/app_theme_mode.dart';
import 'package:flutter_starter/features/settings/presentation/settings/widgets/settings_section.dart';
import 'package:material_ui/material_ui.dart';

/// Theme choice. Reads and writes the app-wide `AppSettingsCubit`.
class SettingsAppearanceSection extends StatelessWidget {
  const SettingsAppearanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsSection(
      title: l10n.settingsAppearanceSection,
      child: BlocSelector<AppSettingsCubit, AppSettingsState, AppThemeMode>(
        selector: (state) => state.themeMode,
        builder: (context, themeMode) => RadioGroup<AppThemeMode>(
          groupValue: themeMode,
          onChanged: (mode) {
            if (mode != null) {
              context.read<AppSettingsCubit>().changeThemeMode(mode);
            }
          },
          child: Column(
            children: [
              for (final mode in AppThemeMode.values)
                RadioListTile<AppThemeMode>(
                  value: mode,
                  title: Text(_label(l10n, mode)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _label(AppLocalizations l10n, AppThemeMode mode) =>
      switch (mode) {
        AppThemeMode.system => l10n.settingsThemeSystem,
        AppThemeMode.light => l10n.settingsThemeLight,
        AppThemeMode.dark => l10n.settingsThemeDark,
      };
}
