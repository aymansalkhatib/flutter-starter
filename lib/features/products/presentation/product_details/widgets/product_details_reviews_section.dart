import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:flutter_starter/features/products/domain/entities/product_review.dart';
import 'package:flutter_starter/features/products/presentation/product_details/widgets/product_review_tile.dart';
import 'package:material_ui/material_ui.dart';

class ProductDetailsReviewsSection extends StatelessWidget {
  const ProductDetailsReviewsSection({required this.reviews, super.key});

  final List<ProductReview> reviews;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Semantics(
          header: true,
          child: Text(
            context.l10n.productDetailsReviews(reviews.length),
            style: context.textTheme.titleMedium,
          ),
        ),
        for (final review in reviews) ProductReviewTile(review: review),
      ],
    );
  }
}
