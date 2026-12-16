import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Locale-aware numbers for the UI. Widgets never show a number with
/// `toString()` or `toStringAsFixed()`.
///
/// ```dart
/// Text(context.formatCurrency(product.price, currencyCode: 'USD'))
/// Text(context.formatDecimal(product.rating))
/// ```
extension NumberFormatting on BuildContext {
  /// `9.5` → `$9.50` (en), `9.50 US$` (ar).
  String formatCurrency(num amount, {required String currencyCode}) =>
      NumberFormat.simpleCurrency(
        locale: _localeTag,
        name: currencyCode,
      ).format(amount);

  /// `3.94` → `3.9` with the default single fraction digit.
  String formatDecimal(num value, {int maxFractionDigits = 1}) =>
      (NumberFormat.decimalPattern(
        _localeTag,
      )..maximumFractionDigits = maxFractionDigits).format(value);

  /// `0.42` → `42%`.
  String formatPercent(double fraction) =>
      NumberFormat.percentPattern(_localeTag).format(fraction);

  String get _localeTag => Localizations.localeOf(this).toLanguageTag();
}
