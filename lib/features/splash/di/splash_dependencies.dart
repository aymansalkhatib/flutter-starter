import 'package:flutter_starter/core/di/service_locator.dart';
import 'package:flutter_starter/features/splash/presentation/splash/cubit/splash_cubit.dart';

/// Called once by `configureDependencies` (lib/app/di/injection.dart).
void registerSplashDependencies() {
  // Presentation
  sl.registerFactory<SplashCubit>(SplashCubit.new);
}
