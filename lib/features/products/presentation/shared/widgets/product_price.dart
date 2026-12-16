import 'package:flutter_starter/core/l10n/number_formatting.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// A product price in the store currency, formatted for the current
/// language. [style] sets the size; the color and weight are fixed.
class ProductPrice extends StatelessWidget {
  const ProductPrice({required this.price, this.style, super.key});

  final double price;
  final TextStyle? style;

  static const String _currencyCode = 'USD';

  @override
  Widget build(BuildContext context) {
    return Text(
      context.formatCurrency(price, currencyCode: _currencyCode),
      style: (style ?? context.textTheme.titleSmall)?.copyWith(
        color: context.colors.primary,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
