import 'package:material_ui/material_ui.dart';

/// Centers [child] and caps its width, so content stays readable on tablets,
/// desktop and web. Scrollable screen bodies wrap their content in it.
class AppMaxWidth extends StatelessWidget {
  const AppMaxWidth({
    required this.child,
    this.maxWidth = AppMaxWidth.content,
    super.key,
  });

  /// Reading content: details, settings, lists of rows.
  static const double content = 640;

  /// Forms: sign-in, profile editing.
  static const double form = 480;

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
