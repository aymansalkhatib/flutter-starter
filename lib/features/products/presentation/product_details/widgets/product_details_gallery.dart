import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/theme/app_durations.dart';
import 'package:flutter_starter/core/theme/app_radius.dart';
import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:flutter_starter/core/widgets/app_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Swipeable product images with a page indicator. Owns its page state,
/// which no one else needs.
class ProductDetailsGallery extends StatefulWidget {
  const ProductDetailsGallery({required this.imageUrls, super.key});

  final List<String> imageUrls;

  @override
  State<ProductDetailsGallery> createState() => _ProductDetailsGalleryState();
}

class _ProductDetailsGalleryState extends State<ProductDetailsGallery> {
  static const double _height = 280;
  static const double _dotSize = 8;

  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.imageUrls;
    final colors = context.colors;
    final l10n = context.l10n;
    return Column(
      spacing: AppSpacing.sm,
      children: [
        SizedBox(
          height: _height,
          child: PageView.builder(
            controller: _controller,
            itemCount: urls.length,
            onPageChanged: (page) => setState(() => _page = page),
            itemBuilder: (context, index) => AppNetworkImage(
              url: urls[index],
              fit: BoxFit.contain,
              borderRadius: AppRadius.md,
              canPreview: true,
              semanticLabel: l10n.productDetailsImageLabel(
                index + 1,
                urls.length,
              ),
            ),
          ),
        ),
        if (urls.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.xxs,
            children: [
              for (var index = 0; index < urls.length; index++)
                AnimatedContainer(
                  duration: AppDurations.fast,
                  width: index == _page ? _dotSize * 2 : _dotSize,
                  height: _dotSize,
                  decoration: BoxDecoration(
                    color: index == _page ? colors.primary : colors.border,
                    borderRadius: AppRadius.sm,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
