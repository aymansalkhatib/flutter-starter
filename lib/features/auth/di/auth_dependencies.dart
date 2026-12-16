import 'package:flutter_starter/core/di/service_locator.dart';
import 'package:flutter_starter/core/network/api_client.dart';
import 'package:flutter_starter/core/session/token_refresher.dart';
import 'package:flutter_starter/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter_starter/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_starter/features/auth/data/repositories/auth_token_refresher_impl.dart';
import 'package:flutter_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_starter/features/auth/domain/usecases/sign_in_use_case.dart';
import 'package:flutter_starter/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';

/// Called once by `configureDependencies` (lib/app/di/injection.dart).
void registerAuthDependencies() {
  // Data
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<PublicApiClient>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remote: sl(), session: sl()),
  );
  // Used by the network layer (core) to renew expired access tokens.
  sl.registerLazySingleton<TokenRefresher>(
    () => AuthTokenRefresherImpl(sl()),
  );

  // Domain
  sl.registerLazySingleton<SignInUseCase>(() => SignInUseCase(sl()));
  sl.registerLazySingleton<SignOutUseCase>(() => SignOutUseCase(sl()));

  // Presentation
  sl.registerFactory<SignInCubit>(() => SignInCubit(signIn: sl()));
}
