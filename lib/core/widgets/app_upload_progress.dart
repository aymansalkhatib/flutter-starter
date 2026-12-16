import 'package:flutter_starter/core/domain/transfer_progress.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/l10n/number_formatting.dart';
import 'package:flutter_starter/core/theme/app_radius.dart';
import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// Progress of an upload or a download: a bar, the percentage and, with
/// [onCancel], a button that stops it. While the size is unknown the bar
/// moves and the text reads "Uploading…".
///
/// ```dart
/// if (state.uploadStatus.isLoading)
///   AppUploadProgress(
///     progress: state.uploadProgress,
///     onCancel: context.read<ProfileCubit>().cancelUpload,
///   ),
/// ```
class AppUploadProgress extends StatelessWidget {
  const AppUploadProgress({required this.progress, this.onCancel, super.key});

  final TransferProgress progress;
  final VoidCallback? onCancel;

  static const double _barHeight = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fraction = progress.fraction;
    final label = fraction == null
        ? l10n.commonUploading
        : context.formatPercent(fraction);
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: AppRadius.sm,
            // The bar announces its own percentage to screen readers.
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: _barHeight,
              semanticsLabel: l10n.commonUploading,
            ),
          ),
        ),
        ExcludeSemantics(
          child: Text(
            label,
            style: context.textTheme.labelLarge?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
        if (onCancel != null)
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: l10n.commonCancel,
            onPressed: onCancel,
          ),
      ],
    );
  }
}
