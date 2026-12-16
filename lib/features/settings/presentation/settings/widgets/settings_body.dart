import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/widgets/app_max_width.dart';
import 'package:flutter_starter/features/settings/presentation/settings/widgets/settings_account_section.dart';
import 'package:flutter_starter/features/settings/presentation/settings/widgets/settings_appearance_section.dart';
import 'package:flutter_starter/features/settings/presentation/settings/widgets/settings_language_section.dart';
import 'package:material_ui/material_ui.dart';

class SettingsBody extends StatelessWidget {
  const SettingsBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: AppSpacing.screen,
      child: AppMaxWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            SettingsAppearanceSection(),
            SettingsLanguageSection(),
            SettingsAccountSection(),
          ],
        ),
      ),
    );
  }
}
