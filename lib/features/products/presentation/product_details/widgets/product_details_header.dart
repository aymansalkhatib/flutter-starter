import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/presentation/product_details/widgets/product_details_gallery.dart';
import 'package:flutter_starter/features/products/presentation/shared/widgets/product_price.dart';
import 'package:flutter_starter/features/products/presentation/shared/widgets/product_rating.dart';
import 'package:material_ui/material_ui.dart';

/// Images, category, title, price and rating.
class ProductDetailsHeader extends StatelessWidget {
  const ProductDetailsHeader({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final images = product.imageUrls.isEmpty
        ? [product.thumbnailUrl]
        : product.imageUrls;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        ProductDetailsGallery(imageUrls: images),
        Text(
          product.category,
          style: textTheme.labelLarge?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        Text(product.title, style: textTheme.titleLarge),
        ProductPrice(price: product.price, style: textTheme.headlineSmall),
        ProductRating(
          rating: product.rating,
          reviewCount: product.reviews.length,
        ),
      ],
    );
  }
}
