import 'package:dio/dio.dart';
import 'package:flutter_starter/core/logging/app_logger.dart';
import 'package:flutter_starter/core/session/session_end_reason.dart';
import 'package:flutter_starter/core/session/session_manager.dart';
import 'package:flutter_starter/core/session/token_refresher.dart';

/// Adds the access token to every request and renews it when the server
/// answers 401.
///
/// As a [QueuedInterceptor] it handles one failed request at a time: when
/// several fail together, the first renews the token and the others, which
/// sent an older token than the current one, are simply resent. The session
/// ends ([SessionEndReason.expired], the router then shows sign-in) only
/// when the server rejects the refresh token, there is none, or a resent
/// request is rejected again. If the refresh call cannot reach the server,
/// the session stays and the request fails like any network error.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this._session,
    required this._refresher,
    required this._retryDio,
  });

  final SessionManager _session;
  final TokenRefresher _refresher;

  /// Has no auth interceptor, so a resent request can neither loop nor wait
  /// on this queue.
  final Dio _retryDio;

  static const String _header = 'Authorization';

  /// Set in `RequestOptions.extra` on a request re-sent with a new token.
  static const String resentKey = 'auth_resent';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _session.accessToken;
    if (token != null) options.headers[_header] = _bearer(token);
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final Object? sentHeader = request.headers[_header];
    if (err.response?.statusCode != 401 || sentHeader == null) {
      return handler.next(err);
    }
    final String token;
    try {
      token = await _tokenToResendWith(
        sentHeader,
        wasResent: request.extra[resentKey] == true,
      );
    } on _SessionRejected {
      await _session.end(reason: SessionEndReason.expired);
      return handler.next(err);
    } on Exception catch (error) {
      AppLogger.warning('Token refresh failed: ${error.runtimeType}');
      return handler.next(err);
    }
    try {
      handler.resolve(await _resend(request, token));
    } on DioException catch (resendError) {
      handler.next(resendError);
    }
  }

  /// A newer token if another request already renewed it, otherwise a
  /// freshly renewed one.
  Future<String> _tokenToResendWith(
    Object sentHeader, {
    required bool wasResent,
  }) async {
    final current = _session.accessToken;
    if (current == null || wasResent) throw const _SessionRejected();
    if (_bearer(current) != sentHeader) return current;
    final refreshToken = _session.refreshToken;
    if (refreshToken == null) throw const _SessionRejected();
    try {
      final tokens = await _refresher.refresh(refreshToken);
      await _session.updateTokens(tokens);
      return tokens.accessToken;
    } on DioException catch (error) {
      const rejected = {400, 401, 403};
      if (rejected.contains(error.response?.statusCode)) {
        throw const _SessionRejected();
      }
      rethrow;
    }
  }

  Future<Response<dynamic>> _resend(RequestOptions request, String token) {
    request.headers[_header] = _bearer(token);
    request.extra[resentKey] = true;
    final body = request.data;
    if (body is FormData) request.data = body.clone();
    return _retryDio.fetch<dynamic>(request);
  }

  static String _bearer(String token) => 'Bearer $token';
}

final class _SessionRejected implements Exception {
  const _SessionRejected();
}
