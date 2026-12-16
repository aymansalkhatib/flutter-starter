import 'package:flutter/painting.dart';

/// Corner radii: [sm] buttons and inputs, [md] cards, [lg] sheets and dialogs.
abstract final class AppRadius {
  static const BorderRadius sm = BorderRadius.all(Radius.circular(8));
  static const BorderRadius md = BorderRadius.all(Radius.circular(12));
  static const BorderRadius lg = BorderRadius.all(Radius.circular(16));

  /// Fully rounded ends: search boxes, chips.
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
}
