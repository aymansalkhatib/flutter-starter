import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/theme/app_colors.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:flutter_starter/core/widgets/app_entrance.dart';
import 'package:material_ui/material_ui.dart';

/// The tagline, fading in last.
class SplashTagline extends StatelessWidget {
  const SplashTagline({super.key});

  static const double _opacity = 0.85;

  @override
  Widget build(BuildContext context) {
    return AppEntrance(
      start: 0.5,
      child: Text(
        context.l10n.splashTagline,
        textAlign: TextAlign.center,
        style: context.textTheme.bodyLarge?.copyWith(
          color: AppColors.onBrand.withValues(alpha: _opacity),
        ),
      ),
    );
  }
}
