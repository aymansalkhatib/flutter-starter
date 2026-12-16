import 'package:flutter_starter/app/router/app_router.dart';
import 'package:flutter_starter/core/config/env.dart';
import 'package:flutter_starter/core/di/service_locator.dart';
import 'package:flutter_starter/core/network/api_client.dart';
import 'package:flutter_starter/core/network/dio_factory.dart';
import 'package:flutter_starter/core/network/interceptors/network_log_interceptor.dart';
import 'package:flutter_starter/core/session/session_manager.dart';
import 'package:flutter_starter/core/session/token_refresher.dart';
import 'package:flutter_starter/core/settings/app_settings_cubit.dart';
import 'package:flutter_starter/core/storage/cache_store.dart';
import 'package:flutter_starter/core/storage/preferences_store.dart';
import 'package:flutter_starter/core/storage/secure_store.dart';
import 'package:flutter_starter/features/auth/di/auth_dependencies.dart';
import 'package:flutter_starter/features/products/di/products_dependencies.dart';
import 'package:flutter_starter/features/settings/di/settings_dependencies.dart';
import 'package:flutter_starter/features/splash/di/splash_dependencies.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// The composition root. Opens storage, restores the session, then
/// registers every dependency. Called once by `bootstrap` before `runApp`.
///
/// Lifetimes:
/// - singletons: stores, session, settings, network clients, router;
/// - lazy singletons: data sources, repositories, use cases (in each
///   feature's `register<Feature>Dependencies`);
/// - factories: cubits, so every screen gets a fresh one that its
///   `BlocProvider` closes.
Future<void> configureDependencies() async {
  await Hive.initFlutter();
  final preferences = await PreferencesStore.open();
  final cache = await CacheStore.open();
  const secureStore = SecureStore();
  final session = SessionManager(
    secureStore: secureStore,
    cacheStore: cache,
    preferences: preferences,
  );
  await session.restore();
  final settings = AppSettingsCubit(preferences);
  String languageCode() => settings.state.language.code;
  final networkLog = NetworkLogLevel.parse(Env.logHttp);
  final publicDio = createPublicDio(
    baseUrl: Env.apiBaseUrl,
    languageCode: languageCode,
    logLevel: networkLog,
  );

  sl
    ..registerSingleton<PreferencesStore>(preferences)
    ..registerSingleton<CacheStore>(cache)
    ..registerSingleton<SecureStore>(secureStore)
    ..registerSingleton<SessionManager>(session)
    ..registerSingleton<AppSettingsCubit>(settings)
    ..registerSingleton<PublicApiClient>(PublicApiClient(publicDio))
    // Lazy: `TokenRefresher` is registered by the auth feature below.
    ..registerLazySingleton<ApiClient>(
      () => ApiClient(
        createDio(
          baseUrl: Env.apiBaseUrl,
          session: session,
          refresher: sl<TokenRefresher>(),
          publicDio: publicDio,
          languageCode: languageCode,
          logLevel: networkLog,
        ),
      ),
    )
    ..registerLazySingleton<GoRouter>(() => createRouter(session));

  // One line per feature, in any order: registrations resolve lazily.
  registerAuthDependencies();
  registerProductsDependencies();
  registerSettingsDependencies();
  registerSplashDependencies();
  // scaffold:feature-registrations (tool/scaffold.dart adds lines above)
}
