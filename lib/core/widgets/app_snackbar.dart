import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// Short feedback at the bottom of the screen. Called from a screen's
/// `<screen>_listener.dart`, never from a cubit or a builder.
abstract final class AppSnackbar {
  static void showError(BuildContext context, String message) => _show(
    context,
    message,
    background: context.colors.error,
    foreground: context.colors.onError,
  );

  static void showSuccess(BuildContext context, String message) => _show(
    context,
    message,
    background: context.colors.success,
    foreground: context.colors.onPrimary,
  );

  static void showInfo(BuildContext context, String message) =>
      _show(context, message);

  static void _show(
    BuildContext context,
    String message, {
    Color? background,
    Color? foreground,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: background,
          content: Text(
            message,
            style: context.textTheme.bodyMedium?.copyWith(color: foreground),
          ),
        ),
      );
  }
}
