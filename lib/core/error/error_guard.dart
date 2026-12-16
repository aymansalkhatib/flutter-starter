import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/error/exceptions.dart';
import 'package:flutter_starter/core/logging/app_logger.dart';

/// Runs a data-layer [action] and converts any exception into a typed
/// [Failure]. Every repository method goes through it, so `DioException`,
/// Hive and JSON errors never reach the domain or the UI.
///
/// ```dart
/// @override
/// Future<Result<Product>> getProduct(int id) => guard(() async {
///   final model = await _remote.fetchProduct(id);
///   return model.toEntity();
/// });
/// ```
Future<Result<T>> guard<T>(Future<T> Function() action) async {
  try {
    return Ok(await action());
  } on DioException catch (error, stackTrace) {
    final failure = _fromDio(error);
    // Expected outcomes (offline, 4xx, cancelled) are not errors to log.
    if (failure is UnexpectedFailure) {
      AppLogger.error(
        'Unexpected network error',
        error: error,
        stackTrace: stackTrace,
      );
    }
    return Err(failure);
  } on CacheException catch (error, stackTrace) {
    AppLogger.error('Cache error', error: error, stackTrace: stackTrace);
    return const Err(CacheFailure());
  } catch (error, stackTrace) {
    AppLogger.error('Unexpected error', error: error, stackTrace: stackTrace);
    return const Err(UnexpectedFailure());
  }
}

Failure _fromDio(DioException error) => switch (error.type) {
  DioExceptionType.connectionTimeout ||
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout ||
  DioExceptionType.transformTimeout => const TimeoutFailure(),
  DioExceptionType.connectionError => const NetworkFailure(),
  DioExceptionType.badResponse => _fromResponse(error.response),
  DioExceptionType.unknown when error.error is SocketException =>
    const NetworkFailure(),
  DioExceptionType.cancel => const CancelledFailure(),
  DioExceptionType.badCertificate ||
  DioExceptionType.unknown => const UnexpectedFailure(),
};

Failure _fromResponse(Response<dynamic>? response) {
  final message = _serverMessage(response?.data);
  return switch (response?.statusCode) {
    401 => UnauthorizedFailure(serverMessage: message),
    413 => const FileTooLargeFailure(),
    final status => ServerFailure(statusCode: status, serverMessage: message),
  };
}

/// Extracts a short, human-readable message from common error bodies:
/// `{"message": "..."}`, `{"message": ["...", "..."]}` or plain text.
String? _serverMessage(Object? body) => switch (body) {
  {'message': final String message} => message,
  {'message': final List<dynamic> messages} => messages.join('\n'),
  final String text when text.isNotEmpty && text.length <= 200 => text,
  _ => null,
};
