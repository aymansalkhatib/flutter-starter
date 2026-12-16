import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// A circle with the first letters of [name], for people or items without a
/// picture; `AppNetworkImage` falls back to it. Screen readers hear the full
/// name, not the letters.
class AppInitialsAvatar extends StatelessWidget {
  const AppInitialsAvatar({required this.name, this.size = 56, super.key});

  final String name;

  /// Diameter of the circle.
  final double size;

  static const double _paddingFactor = 0.2;

  /// The first letter of the first two words, upper-cased. A zero-width
  /// non-joiner keeps Arabic letters apart (م‌ع, not the word مع).
  static String initialsOf(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word.characters.first.toUpperCase())
      .join('‌');

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: EdgeInsets.all(size * _paddingFactor),
            child: FittedBox(
              child: Text(
                initialsOf(name),
                maxLines: 1,
                style: context.textTheme.titleMedium?.copyWith(
                  color: colors.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
