import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/di/service_locator.dart';
import 'package:flutter_starter/features/splash/presentation/splash/cubit/splash_cubit.dart';
import 'package:flutter_starter/features/splash/presentation/splash/widgets/splash_body.dart';
import 'package:flutter_starter/features/splash/presentation/splash/widgets/splash_listener.dart';
import 'package:material_ui/material_ui.dart';

/// Route: `SplashRoute` (`/splash`), public. The router's initial location.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SplashCubit>()..start(),
      child: const SplashListener(child: Scaffold(body: SplashBody())),
    );
  }
}
