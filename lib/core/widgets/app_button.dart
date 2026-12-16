import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

enum AppButtonVariant { primary, secondary, text }

/// The app's only button. Look and size come from the theme; this widget
/// adds variants, an optional icon, and a loading state that blocks taps.
///
/// `onPressed: null` renders the button disabled.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;

  static const double _spinnerSize = 20;

  @override
  Widget build(BuildContext context) {
    final onTap = isLoading ? null : onPressed;
    final content = isLoading
        ? SizedBox.square(
            dimension: _spinnerSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              semanticsLabel: label,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              if (icon != null) Icon(icon),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    return switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: onTap,
        child: content,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: onTap,
        child: content,
      ),
      AppButtonVariant.text => TextButton(onPressed: onTap, child: content),
    };
  }
}
