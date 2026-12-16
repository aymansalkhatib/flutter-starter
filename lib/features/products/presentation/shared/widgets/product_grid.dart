import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/presentation/shared/widgets/product_card.dart';
import 'package:material_ui/material_ui.dart';

/// A sliver grid of [ProductCard]s whose column count follows the screen
/// width. The list and search screens share it; each decides what a tap
/// does.
class ProductGrid extends StatelessWidget {
  const ProductGrid({required this.products, required this.onTap, super.key});

  final List<Product> products;
  final ValueChanged<Product> onTap;

  static const double _maxTileWidth = 220;
  static const double _tileAspectRatio = 0.62;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: AppSpacing.screen,
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: _maxTileWidth,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: _tileAspectRatio,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            product: product,
            onTap: () => onTap(product),
          );
        },
      ),
    );
  }
}
