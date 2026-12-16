import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/features/settings/presentation/settings/widgets/settings_section.dart';
import 'package:flutter_starter/features/settings/presentation/settings/widgets/settings_sign_out_tile.dart';
import 'package:material_ui/material_ui.dart';

class SettingsAccountSection extends StatelessWidget {
  const SettingsAccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: context.l10n.settingsAccountSection,
      child: const SettingsSignOutTile(),
    );
  }
}
