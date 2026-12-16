import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/theme/app_durations.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:flutter_starter/core/widgets/app_image_viewer_dialog.dart';
import 'package:flutter_starter/core/widgets/app_initials_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// Network image with disk cache, a fade-in, a neutral placeholder and an
/// error state. Always give it a size (or a sized parent) and a
/// [semanticLabel].
///
/// Without an image (null or empty [url]) or when it fails to load, it shows
/// [fallbackAsset], else the initials of [fallbackName], else a plain box.
/// An empty URL never touches the network: skeletons rely on it.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.semanticLabel,
    this.fallbackAsset,
    this.fallbackName,
    this.canPreview = false,
    super.key,
  });

  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String? semanticLabel;

  /// An image from `AppAssets`, shown when there is no image or it fails.
  final String? fallbackAsset;

  /// A person's or item's name, shown as initials (`AppInitialsAvatar`)
  /// when there is no image or it fails and [fallbackAsset] is not set.
  final String? fallbackName;

  /// Long-press opens the image full screen (`AppImageViewerDialog`).
  final bool canPreview;

  static const double _avatarSize = 56;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final url = this.url ?? '';
    final asset = fallbackAsset;
    final name = fallbackName?.trim() ?? '';
    final fallback = asset != null
        ? Image.asset(asset, width: width, height: height, fit: fit)
        : name.isNotEmpty
        ? Center(
            child: AppInitialsAvatar(
              name: name,
              size: math.min(width ?? _avatarSize, height ?? _avatarSize),
            ),
          )
        : null;
    final animate = !MediaQuery.disableAnimationsOf(context);
    final content = url.isEmpty
        ? SizedBox(
            width: width,
            height: height,
            child: fallback ?? ColoredBox(color: colors.surfaceMuted),
          )
        : CachedNetworkImage(
            imageUrl: url,
            width: width,
            height: height,
            fit: fit,
            fadeInDuration: animate ? AppDurations.normal : Duration.zero,
            fadeOutDuration: animate ? AppDurations.fast : Duration.zero,
            // A truncated or empty cached file (killed download, crash) would
            // otherwise be served as a valid hit until it goes stale: drop it
            // so the next display downloads the image again.
            errorListener: (_) => CachedNetworkImage.evictFromCache(url),
            placeholder: (context, url) =>
                ColoredBox(color: colors.surfaceMuted),
            errorWidget: (context, url, error) => SizedBox(
              width: width,
              height: height,
              child:
                  fallback ??
                  ColoredBox(
                    color: colors.surfaceMuted,
                    child: Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
            ),
          );
    final radius = borderRadius;
    final image = Semantics(
      label: semanticLabel,
      image: true,
      child: radius == null
          ? content
          : ClipRRect(borderRadius: radius, child: content),
    );
    if (!canPreview || url.isEmpty) return image;

    void openPreview() => AppImageViewerDialog.show(
      context,
      url: url,
      semanticLabel: semanticLabel,
    );
    return Semantics(
      onLongPress: openPreview,
      onLongPressHint: context.l10n.commonViewFullScreen,
      child: GestureDetector(
        onLongPress: openPreview,
        excludeFromSemantics: true,
        child: image,
      ),
    );
  }
}
