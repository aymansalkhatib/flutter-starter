import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:flutter_starter/core/widgets/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// Full-area empty state: an icon, a title, a hint and an optional action.
class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String? message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  static const double _iconSize = 48;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final label = actionLabel;
    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.screen,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            Icon(icon, size: _iconSize, color: colors.textSecondary),
            Text(
              title,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (message != null)
              Text(
                message!,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            if (label != null && onAction != null)
              AppButton(
                label: label,
                variant: AppButtonVariant.secondary,
                onPressed: onAction,
              ),
          ],
        ),
      ),
    );
  }
}
