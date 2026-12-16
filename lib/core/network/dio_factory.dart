import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_starter/core/network/interceptors/auth_interceptor.dart';
import 'package:flutter_starter/core/network/interceptors/locale_interceptor.dart';
import 'package:flutter_starter/core/network/interceptors/network_log_interceptor.dart';
import 'package:flutter_starter/core/network/interceptors/retry_interceptor.dart';
import 'package:flutter_starter/core/session/session_manager.dart';
import 'package:flutter_starter/core/session/token_refresher.dart';

/// The Dio behind `PublicApiClient`: no token, no refresh. `AuthInterceptor`
/// also uses it to resend a request after renewing the token.
Dio createPublicDio({
  required String baseUrl,
  required String Function() languageCode,
  required NetworkLogLevel logLevel,
}) {
  final dio = _baseDio(baseUrl);
  dio.interceptors.addAll([
    ..._outcomeLog(logLevel),
    RetryInterceptor(dio),
    LocaleInterceptor(languageCode),
    ..._requestLog(logLevel),
  ]);
  return dio;
}

/// The Dio behind `ApiClient`: adds the session token, renews it on 401 and
/// ends the session when it cannot.
Dio createDio({
  required String baseUrl,
  required SessionManager session,
  required TokenRefresher refresher,
  required Dio publicDio,
  required String Function() languageCode,
  required NetworkLogLevel logLevel,
}) {
  final dio = _baseDio(baseUrl);
  dio.interceptors.addAll([
    ..._outcomeLog(logLevel),
    AuthInterceptor(
      session: session,
      refresher: refresher,
      retryDio: publicDio,
    ),
    RetryInterceptor(dio),
    LocaleInterceptor(languageCode),
    ..._requestLog(logLevel),
  ]);
  return dio;
}

/// First in the chain: logs every response and error before another
/// interceptor acts on it (a 401 before the refresh, a failure before a
/// retry). Debug builds only.
List<Interceptor> _outcomeLog(NetworkLogLevel level) => [
  if (kDebugMode) NetworkLogInterceptor(level: level, logRequests: false),
];

/// Last in the chain: logs each request with the headers really sent.
List<Interceptor> _requestLog(NetworkLogLevel level) => [
  if (kDebugMode) NetworkLogInterceptor(level: level, logOutcomes: false),
];

/// Timeouts are mandatory: a request without one can leave a screen in
/// `loading` forever.
Dio _baseDio(String baseUrl) => Dio(
  BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 15),
    sendTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: const {'Accept': 'application/json'},
  ),
);
