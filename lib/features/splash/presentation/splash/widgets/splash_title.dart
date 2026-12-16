import 'package:flutter_starter/core/l10n/l10n.dart';
import 'package:flutter_starter/core/theme/app_colors.dart';
import 'package:flutter_starter/core/theme/theme_context.dart';
import 'package:flutter_starter/core/widgets/app_entrance.dart';
import 'package:material_ui/material_ui.dart';

/// The app name, sliding up after the logo.
class SplashTitle extends StatelessWidget {
  const SplashTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return AppEntrance(
      start: 0.3,
      end: 0.85,
      slideFrom: const Offset(0, 0.4),
      child: Text(
        context.l10n.appTitle,
        textAlign: TextAlign.center,
        style: context.textTheme.headlineMedium?.copyWith(
          color: AppColors.onBrand,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
