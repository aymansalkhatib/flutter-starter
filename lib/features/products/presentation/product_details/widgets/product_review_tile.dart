import 'package:flutter_starter/core/l10n/date_formatting.dart';
import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:flutter_starter/features/products/domain/entities/product_review.dart';
import 'package:flutter_starter/features/products/presentation/shared/widgets/product_rating.dart';
import 'package:material_ui/material_ui.dart';

/// One review. An item widget: data in, no cubit, no navigation.
class ProductReviewTile extends StatelessWidget {
  const ProductReviewTile({required this.review, super.key});

  final ProductReview review;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final secondary = context.colors.textSecondary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xxs,
          children: [
            Row(
              spacing: AppSpacing.xs,
              children: [
                Expanded(
                  child: Text(
                    review.reviewerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall,
                  ),
                ),
                Text(
                  context.formatRelative(review.date),
                  style: textTheme.bodySmall?.copyWith(color: secondary),
                ),
              ],
            ),
            ProductRating(rating: review.rating.toDouble()),
            Text(review.comment, style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
