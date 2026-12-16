import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_starter/core/theme/app_colors.dart';
import 'package:flutter_starter/core/theme/app_durations.dart';
import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// A network image full screen on black: pinch to zoom, tap anywhere or the
/// close button to leave. Open it with [AppImageViewerDialog.show];
/// `AppNetworkImage(canPreview: true)` does on long-press.
class AppImageViewerDialog extends StatelessWidget {
  const AppImageViewerDialog({
    required this.url,
    this.semanticLabel,
    super.key,
  });

  final String url;
  final String? semanticLabel;

  static const double _maxScale = 4;
  static const double _errorIconSize = 56;

  static Future<void> show(
    BuildContext context, {
    required String url,
    String? semanticLabel,
  }) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: AppColors.mediaBackdrop,
      transitionDuration: animate ? AppDurations.normal : Duration.zero,
      pageBuilder: (context, animation, secondaryAnimation) =>
          AppImageViewerDialog(url: url, semanticLabel: semanticLabel),
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
            child: child,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const brokenImage = Icon(
      Icons.broken_image_outlined,
      size: _errorIconSize,
      color: AppColors.onMediaBackdrop,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: InteractiveViewer(
                    maxScale: _maxScale,
                    child: Center(
                      child: Semantics(
                        label: semanticLabel,
                        image: true,
                        child: url.isEmpty
                            ? brokenImage
                            : CachedNetworkImage(
                                imageUrl: url,
                                fit: BoxFit.contain,
                                errorListener: (_) =>
                                    CachedNetworkImage.evictFromCache(url),
                                placeholder: (context, url) =>
                                    const CircularProgressIndicator(
                                      color: AppColors.onMediaBackdrop,
                                    ),
                                errorWidget: (context, url, error) =>
                                    brokenImage,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
              const PositionedDirectional(
                top: AppSpacing.xs,
                end: AppSpacing.xs,
                child: CloseButton(color: AppColors.onMediaBackdrop),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
