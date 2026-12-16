import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/l10n/number_formatting.dart';
import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// Star rating, with the number of reviews when [reviewCount] is given.
class ProductRating extends StatelessWidget {
  const ProductRating({required this.rating, this.reviewCount, super.key});

  final double rating;
  final int? reviewCount;

  static const double _starSize = 18;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final count = reviewCount;
    return Row(
      spacing: AppSpacing.xxs,
      children: [
        Icon(Icons.star_rounded, size: _starSize, color: colors.warning),
        Text(context.formatDecimal(rating), style: textTheme.labelLarge),
        if (count != null)
          Flexible(
            child: Text(
              context.l10n.productDetailsReviews(count),
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}
