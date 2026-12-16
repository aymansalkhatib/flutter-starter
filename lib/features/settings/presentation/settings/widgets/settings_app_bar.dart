import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class SettingsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SettingsAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(title: Text(context.l10n.settingsTitle));
  }
}
