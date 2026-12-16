import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/l10n/failure_message.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:flutter_starter/core/widgets/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// Full-area error state. Shows the retry button only when [onRetry] is set
/// and the failure is retryable.
class AppFailureView extends StatelessWidget {
  const AppFailureView({required this.failure, this.onRetry, super.key});

  final Failure failure;
  final VoidCallback? onRetry;

  static const double _iconSize = 48;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = context.textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.screen,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            Icon(Icons.error_outline, size: _iconSize, color: colors.error),
            Text(
              l10n.errorTitle,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            Text(
              failure.message(l10n),
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null && failure.isRetryable)
              AppButton(
                label: l10n.commonRetry,
                icon: Icons.refresh,
                variant: AppButtonVariant.secondary,
                onPressed: onRetry,
              ),
          ],
        ),
      ),
    );
  }
}
