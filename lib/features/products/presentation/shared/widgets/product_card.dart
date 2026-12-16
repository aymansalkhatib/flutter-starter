import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:flutter_starter/core/widgets/app_network_image.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/presentation/shared/widgets/product_price.dart';
import 'package:flutter_starter/features/products/presentation/shared/widgets/product_rating.dart';
import 'package:material_ui/material_ui.dart';

/// One product in the grid. An item widget: data in, tap out, no cubit.
/// The image takes the space the text leaves, so large fonts never overflow.
class ProductCard extends StatelessWidget {
  const ProductCard({required this.product, required this.onTap, super.key});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: AppNetworkImage(
                  url: product.thumbnailUrl,
                  fit: BoxFit.contain,
                  semanticLabel: product.title,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xxs,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium,
                  ),
                  ProductPrice(price: product.price),
                  ProductRating(rating: product.rating),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
