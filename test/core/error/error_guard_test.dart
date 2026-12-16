import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/error/error_guard.dart';
import 'package:flutter_starter/core/error/exceptions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final request = RequestOptions(path: '/test');

  DioException dioError(
    DioExceptionType type, {
    int? statusCode,
    Object? body,
    Object? cause,
  }) => DioException(
    requestOptions: request,
    type: type,
    error: cause,
    response: statusCode == null
        ? null
        : Response<Object?>(
            requestOptions: request,
            statusCode: statusCode,
            data: body,
          ),
  );

  Future<Failure?> failureOf(Exception error) async {
    final result = await guard<void>(() async => throw error);
    return switch (result) {
      Ok() => null,
      Err(:final failure) => failure,
    };
  }

  test('wraps the value in Ok', () async {
    expect(await guard(() async => 42), const Ok(42));
  });

  test('maps every timeout to TimeoutFailure', () async {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.transformTimeout,
    ]) {
      expect(await failureOf(dioError(type)), const TimeoutFailure());
    }
  });

  test('maps a missing connection to NetworkFailure', () async {
    expect(
      await failureOf(dioError(DioExceptionType.connectionError)),
      const NetworkFailure(),
    );
    expect(
      await failureOf(
        dioError(
          DioExceptionType.unknown,
          cause: const SocketException('offline'),
        ),
      ),
      const NetworkFailure(),
    );
  });

  test('maps 401 to UnauthorizedFailure with the server message', () async {
    final failure = await failureOf(
      dioError(
        DioExceptionType.badResponse,
        statusCode: 401,
        body: {'message': 'Wrong password'},
      ),
    );
    expect(failure, const UnauthorizedFailure(serverMessage: 'Wrong password'));
  });

  test('maps 413 to FileTooLargeFailure', () async {
    final failure = await failureOf(
      dioError(DioExceptionType.badResponse, statusCode: 413),
    );

    expect(failure, const FileTooLargeFailure());
  });

  test('maps other statuses to ServerFailure, retryable from 500', () async {
    final notFound = await failureOf(
      dioError(DioExceptionType.badResponse, statusCode: 404),
    );
    final serverDown = await failureOf(
      dioError(
        DioExceptionType.badResponse,
        statusCode: 503,
        body: {
          'message': ['Maintenance', 'Back soon'],
        },
      ),
    );
    expect(notFound, const ServerFailure(statusCode: 404));
    expect(notFound!.isRetryable, isFalse);
    expect(
      serverDown,
      const ServerFailure(
        statusCode: 503,
        serverMessage: 'Maintenance\nBack soon',
      ),
    );
    expect(serverDown!.isRetryable, isTrue);
  });

  test('maps a cancelled request to CancelledFailure', () async {
    expect(
      await failureOf(dioError(DioExceptionType.cancel)),
      const CancelledFailure(),
    );
  });

  test('maps a CacheException to CacheFailure', () async {
    expect(
      await failureOf(const CacheException('disk full')),
      const CacheFailure(),
    );
  });

  test('maps anything else to UnexpectedFailure', () async {
    expect(
      await failureOf(const FormatException('bad json')),
      const UnexpectedFailure(),
    );
  });
}
