import 'package:flutter_starter/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Shortcuts to the active theme. The only way widgets read colors and text
/// styles: `context.colors.primary`, `context.textTheme.titleMedium`.
extension ThemeContext on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ??
      (throw StateError('AppColors missing: build ThemeData with AppTheme.'));

  TextTheme get textTheme => Theme.of(this).textTheme;
}
