import 'package:flutter_starter/app/router/app_routes.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class ProductsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ProductsAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppBar(
      title: Text(l10n.productsTitle),
      actions: [
        IconButton(
          tooltip: l10n.productsSearchTooltip,
          icon: const Icon(Icons.search),
          onPressed: () => const ProductsSearchRoute().go(context),
        ),
        IconButton(
          tooltip: l10n.settingsTitle,
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => const SettingsRoute().go(context),
        ),
      ],
    );
  }
}
