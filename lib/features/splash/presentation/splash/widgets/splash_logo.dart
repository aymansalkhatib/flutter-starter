import 'package:flutter_starter/core/theme/app_assets.dart';
import 'package:flutter_starter/core/widgets/app_entrance.dart';
import 'package:material_ui/material_ui.dart';

/// The brand mark, scaling in first.
class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key});

  static const double _size = 96;

  @override
  Widget build(BuildContext context) {
    return const AppEntrance(
      end: 0.6,
      scaleFrom: 0.7,
      child: Image(
        image: AssetImage(AppImages.logoMark),
        width: _size,
        height: _size,
        excludeFromSemantics: true,
      ),
    );
  }
}
