import 'package:flutter_starter/app/router/app_routes.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/widgets/app_empty_view.dart';
import 'package:material_ui/material_ui.dart';

class NotFoundBody extends StatelessWidget {
  const NotFoundBody({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: AppEmptyView(
        icon: Icons.explore_off_outlined,
        title: l10n.notFoundTitle,
        message: l10n.notFoundMessage,
        actionLabel: l10n.notFoundAction,
        onAction: () => const ProductsRoute().go(context),
      ),
    );
  }
}
