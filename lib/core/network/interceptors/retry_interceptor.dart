import 'package:dio/dio.dart';

/// Retries idempotent requests (GET, HEAD) that failed because of the
/// network or a temporarily unavailable server (502, 503, 504), waiting a
/// little longer before each attempt. Other requests are never repeated: a
/// repeated POST could create something twice.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(
    this._dio, {
    this.delays = const [Duration(milliseconds: 400), Duration(seconds: 1)],
  });

  final Dio _dio;

  /// One entry per retry: the wait before it.
  final List<Duration> delays;

  /// Retries done so far, in `RequestOptions.extra` (the network log shows it).
  static const String attemptKey = 'retry_attempt';
  static const Set<String> _idempotent = {'GET', 'HEAD'};
  static const Set<int> _retryableStatus = {502, 503, 504};

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final attempt = request.extra[attemptKey] as int? ?? 0;
    if (attempt >= delays.length || !_isRetryable(err)) {
      return handler.next(err);
    }
    await Future<void>.delayed(delays[attempt]);
    request.extra[attemptKey] = attempt + 1;
    try {
      handler.resolve(await _dio.fetch<dynamic>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _isRetryable(DioException err) {
    if (!_idempotent.contains(err.requestOptions.method.toUpperCase())) {
      return false;
    }
    return switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => _retryableStatus.contains(
        err.response?.statusCode,
      ),
      _ => false,
    };
  }
}
