import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Shows [child] as a shimmering placeholder while content loads.
///
/// Build the real layout with placeholder data inside it, so the loading
/// state has the same shape as the loaded one (see `ProductsSkeleton`).
/// Images with an empty URL render as plain boxes. Screen readers hear
/// "loading" instead of the placeholder text.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({required this.child, this.enabled = true, super.key});

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: context.l10n.commonLoading,
      excludeSemantics: enabled,
      child: Skeletonizer(
        enabled: enabled,
        effect: ShimmerEffect(
          baseColor: colors.surfaceMuted,
          highlightColor: colors.surface,
        ),
        child: child,
      ),
    );
  }
}
