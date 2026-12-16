import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// A titled card that groups related settings. Every section of this screen
/// is built with it, so they all look the same.
class SettingsSection extends StatelessWidget {
  const SettingsSection({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: context.textTheme.titleSmall?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
        ),
        Card(child: child),
      ],
    );
  }
}
