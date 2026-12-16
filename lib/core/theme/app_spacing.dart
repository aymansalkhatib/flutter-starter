import 'package:flutter/painting.dart';

/// The spacing scale (4-pt grid). Every padding, gap and margin uses one of
/// these values; use `Column(spacing: AppSpacing.md)` for gaps.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Padding around a screen's content.
  static const EdgeInsets screen = EdgeInsets.all(md);
}
