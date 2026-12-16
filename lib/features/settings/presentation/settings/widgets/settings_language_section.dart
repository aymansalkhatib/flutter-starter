import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/settings/app_language.dart';
import 'package:flutter_starter/core/settings/app_settings_cubit.dart';
import 'package:flutter_starter/core/settings/app_settings_state.dart';
import 'package:flutter_starter/features/settings/presentation/settings/widgets/settings_section.dart';
import 'package:material_ui/material_ui.dart';

/// Language choice. Each language is named in its own language, so users
/// can find theirs whatever the current one is.
class SettingsLanguageSection extends StatelessWidget {
  const SettingsLanguageSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsSection(
      title: l10n.settingsLanguageSection,
      child: BlocSelector<AppSettingsCubit, AppSettingsState, AppLanguage>(
        selector: (state) => state.language,
        builder: (context, language) => RadioGroup<AppLanguage>(
          groupValue: language,
          onChanged: (selected) {
            if (selected != null) {
              context.read<AppSettingsCubit>().changeLanguage(selected);
            }
          },
          child: Column(
            children: [
              for (final option in AppLanguage.values)
                RadioListTile<AppLanguage>(
                  value: option,
                  title: Text(_label(l10n, option)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _label(AppLocalizations l10n, AppLanguage language) =>
      switch (language) {
        AppLanguage.english => l10n.settingsLanguageEnglish,
        AppLanguage.arabic => l10n.settingsLanguageArabic,
      };
}
