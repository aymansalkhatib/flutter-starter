import 'package:flutter/services.dart';
import 'package:flutter_starter/core/theme/app_colors.dart';
import 'package:flutter_starter/core/theme/app_spacing.dart';
import 'package:flutter_starter/features/splash/presentation/splash/widgets/splash_logo.dart';
import 'package:flutter_starter/features/splash/presentation/splash/widgets/splash_tagline.dart';
import 'package:flutter_starter/features/splash/presentation/splash/widgets/splash_title.dart';
import 'package:material_ui/material_ui.dart';

/// The brand gradient (continuing the native launch screen) with the logo,
/// the app name and the tagline entering one after the other.
class SplashBody extends StatelessWidget {
  const SplashBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: AppColors.brandGradient),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: AppSpacing.screen,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.md,
                children: [SplashLogo(), SplashTitle(), SplashTagline()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
