import 'package:dio/dio.dart';
import 'package:flutter_starter/core/network/interceptors/auth_interceptor.dart';
import 'package:flutter_starter/core/session/session_end_reason.dart';
import 'package:flutter_starter/core/session/session_manager.dart';
import 'package:flutter_starter/core/session/session_tokens.dart';
import 'package:flutter_starter/core/session/token_refresher.dart';
import 'package:flutter_starter/core/storage/cache_store.dart';
import 'package:flutter_starter/core/storage/preferences_store.dart';
import 'package:flutter_starter/core/storage/secure_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fake_http_adapter.dart';

class MockRefresher extends Mock implements TokenRefresher {}

class MockSecureStore extends Mock implements SecureStore {}

class MockCacheStore extends Mock implements CacheStore {}

class MockPreferencesStore extends Mock implements PreferencesStore {}

void main() {
  late MockRefresher refresher;
  late SessionManager session;
  late FakeHttpAdapter adapter;
  late Dio dio;

  const renewed = SessionTokens(accessToken: 'new', refreshToken: 'refresh-2');

  DioException refreshError({int? status}) => DioException(
    requestOptions: RequestOptions(path: '/auth/refresh'),
    type: status == null
        ? DioExceptionType.connectionError
        : DioExceptionType.badResponse,
    response: status == null
        ? null
        : Response<Object?>(
            requestOptions: RequestOptions(path: '/auth/refresh'),
            statusCode: status,
          ),
  );

  setUp(() async {
    final secureStore = MockSecureStore();
    final cacheStore = MockCacheStore();
    final preferences = MockPreferencesStore();
    when(() => secureStore.write(any(), any())).thenAnswer((_) async {});
    when(() => secureStore.delete(any())).thenAnswer((_) async {});
    when(cacheStore.clear).thenAnswer((_) async {});
    when(() => preferences.write(any(), any())).thenAnswer((_) async {});
    when(() => preferences.delete(any())).thenAnswer((_) async {});
    session = SessionManager(
      secureStore: secureStore,
      cacheStore: cacheStore,
      preferences: preferences,
    );
    await session.start(
      const SessionTokens(accessToken: 'old', refreshToken: 'refresh-1'),
    );

    refresher = MockRefresher();
    // The server accepts only the renewed token.
    adapter = FakeHttpAdapter((request) async {
      final accepted = request.headers['Authorization'] == 'Bearer new';
      return accepted
          ? FakeHttpAdapter.json({'ok': true})
          : FakeHttpAdapter.json({'message': 'Token Expired!'}, status: 401);
    });
    final retryDio = Dio()..httpClientAdapter = adapter;
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(
        AuthInterceptor(
          session: session,
          refresher: refresher,
          retryDio: retryDio,
        ),
      );
  });

  test('sends the access token', () async {
    when(() => refresher.refresh(any())).thenAnswer((_) async => renewed);

    await dio.get<Object?>('/items');

    expect(adapter.sentHeaders.first['Authorization'], 'Bearer old');
    expect(adapter.sentHeaders.last['Authorization'], 'Bearer new');
  });

  test('renews an expired token and resends the request', () async {
    when(() => refresher.refresh('refresh-1')).thenAnswer((_) async => renewed);

    final response = await dio.get<Map<String, dynamic>>('/items');

    expect(response.data, {'ok': true});
    expect(session.accessToken, 'new');
    expect(session.refreshToken, 'refresh-2');
  });

  test('renews once when several requests expire together', () async {
    when(() => refresher.refresh(any())).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return renewed;
    });

    final responses = await Future.wait([
      dio.get<Object?>('/a'),
      dio.get<Object?>('/b'),
      dio.get<Object?>('/c'),
    ]);

    expect(responses.map((r) => r.statusCode), [200, 200, 200]);
    verify(() => refresher.refresh(any())).called(1);
  });

  test('ends the session when the refresh token is rejected', () async {
    when(() => refresher.refresh(any())).thenThrow(refreshError(status: 401));

    await expectLater(dio.get<Object?>('/items'), throwsA(isA<DioException>()));

    expect(session.isAuthenticated, isFalse);
    expect(session.lastEndReason, SessionEndReason.expired);
  });

  test('keeps the session when the refresh cannot reach the server', () async {
    when(() => refresher.refresh(any())).thenThrow(refreshError());

    await expectLater(dio.get<Object?>('/items'), throwsA(isA<DioException>()));

    expect(session.isAuthenticated, isTrue);
  });

  test('ends the session when there is no refresh token', () async {
    await session.end();
    await session.start(const SessionTokens(accessToken: 'old'));

    await expectLater(dio.get<Object?>('/items'), throwsA(isA<DioException>()));

    expect(session.lastEndReason, SessionEndReason.expired);
    verifyNever(() => refresher.refresh(any()));
  });
}
