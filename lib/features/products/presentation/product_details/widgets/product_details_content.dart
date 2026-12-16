import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/widgets/app_max_width.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/presentation/product_details/widgets/product_details_description_section.dart';
import 'package:flutter_starter/features/products/presentation/product_details/widgets/product_details_header.dart';
import 'package:flutter_starter/features/products/presentation/product_details/widgets/product_details_reviews_section.dart';
import 'package:material_ui/material_ui.dart';

/// The loaded screen: header, description, reviews.
class ProductDetailsContent extends StatelessWidget {
  const ProductDetailsContent({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: AppSpacing.screen,
      child: AppMaxWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            ProductDetailsHeader(product: product),
            ProductDetailsDescriptionSection(
              description: product.description,
            ),
            if (product.reviews.isNotEmpty)
              ProductDetailsReviewsSection(reviews: product.reviews),
          ],
        ),
      ),
    );
  }
}
