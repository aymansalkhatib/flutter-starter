import 'package:flutter_starter/core/di/service_locator.dart';
import 'package:flutter_starter/features/settings/presentation/settings/cubit/settings_cubit.dart';

/// Called once by `configureDependencies` (lib/app/di/injection.dart).
void registerSettingsDependencies() {
  // Presentation (`SignOutUseCase` is registered by the auth feature)
  sl.registerFactory<SettingsCubit>(() => SettingsCubit(signOut: sl()));
}
