import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// "23 results", above the grid.
class ProductsSearchHeader extends StatelessWidget {
  const ProductsSearchHeader({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.md,
        top: AppSpacing.md,
        end: AppSpacing.md,
      ),
      child: Text(
        context.l10n.productsSearchResultCount(count),
        style: context.textTheme.titleSmall?.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
    );
  }
}
