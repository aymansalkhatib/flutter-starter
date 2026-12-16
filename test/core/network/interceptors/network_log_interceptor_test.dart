import 'package:dio/dio.dart';
import 'package:flutter_starter/core/network/interceptors/network_log_interceptor.dart';
import 'package:flutter_starter/core/network/interceptors/retry_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/captured_logs.dart';
import '../../../helpers/fake_http_adapter.dart';

void main() {
  Dio dioWith(
    NetworkLogLevel level,
    Future<ResponseBody> Function(RequestOptions) respond,
  ) => Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = FakeHttpAdapter(respond)
    ..interceptors.add(NetworkLogInterceptor(level: level));

  test('parses levels, falling back to basic', () {
    expect(NetworkLogLevel.parse('BODY'), NetworkLogLevel.body);
    expect(NetworkLogLevel.parse('none'), NetworkLogLevel.none);
    expect(NetworkLogLevel.parse('verbose'), NetworkLogLevel.basic);
  });

  test('basic: one numbered line per request and response', () async {
    final logs = captureLogs();
    final dio = dioWith(
      NetworkLogLevel.basic,
      (_) async => FakeHttpAdapter.json({'ok': true}),
    );

    await dio.get<Object?>('/items', queryParameters: {'page': 2});

    expect(logs.entries, hasLength(2));
    final [request, response] = logs.entries;
    expect(
      request,
      matches(r'HTTP  → GET #\d+ https://api.test/items\?page=2'),
    );
    expect(response, contains('← 200 OK · GET #'));
    expect(response, contains(' ms'));
    expect(response, contains('https://api.test/items?page=2'));
  });

  test('body: boxes with masked headers and bodies', () async {
    final logs = captureLogs();
    final dio = dioWith(
      NetworkLogLevel.body,
      (_) async =>
          FakeHttpAdapter.json({'accessToken': 'secret-token', 'id': 7}),
    );

    await dio.post<Object?>(
      '/auth/login',
      data: {'username': 'emily', 'password': 'hunter2'},
      options: Options(headers: {'Authorization': 'Bearer abc.def'}),
    );

    final text = logs.text;
    expect(text, contains('┌─ → POST #'));
    expect(text, contains('├─ Headers'));
    expect(text, contains('Authorization: Bearer ••••••'));
    expect(text, contains('"username": "emily"'));
    expect(text, contains('"password": "••••••"'));
    expect(text, contains('"accessToken": "••••••"'));
    expect(text, contains('"id": 7'));
    expect(text, contains('└─'));
    for (final secret in ['abc.def', 'hunter2', 'secret-token']) {
      expect(text, isNot(contains(secret)));
    }
  });

  test('masks sensitive query values in the URL', () async {
    final logs = captureLogs();
    final dio = dioWith(
      NetworkLogLevel.basic,
      (_) async => FakeHttpAdapter.json({}),
    );

    await dio.get<Object?>('/reset', queryParameters: {'token': 'abc', 'a': 1});

    expect(logs.text, contains('/reset?token=••••••&a=1'));
    expect(logs.text, isNot(contains('abc')));
  });

  test('lists form fields and files', () async {
    final logs = captureLogs();
    final dio = dioWith(
      NetworkLogLevel.body,
      (_) async => FakeHttpAdapter.json({}),
    );

    await dio.post<Object?>(
      '/upload',
      data: FormData.fromMap({
        'title': 'Report',
        'pin': '1234',
        'file': MultipartFile.fromBytes([1, 2, 3], filename: 'a.png'),
      }),
    );

    final text = logs.text;
    expect(text, contains('Form · multipart'));
    expect(text, contains('title: Report'));
    expect(text, contains('pin: ••••••'));
    expect(text, contains('file: 📎 a.png'));
    expect(text, contains('3 B'));
  });

  test('logs a failed call with the server message', () async {
    final logs = captureLogs();
    final dio = dioWith(
      NetworkLogLevel.headers,
      (_) async => FakeHttpAdapter.json({
        'message': 'Token Expired!',
      }, status: 401),
    );

    await expectLater(
      dio.get<Object?>('/me'),
      throwsA(isA<DioException>()),
    );

    expect(logs.text, contains('✕ 401 Unauthorized · GET #'));
    expect(logs.text, contains('Token Expired!'));
  });

  test('logs a cancelled call on one grey line', () async {
    final logs = captureLogs();
    final cancel = CancelToken();
    final dio = dioWith(NetworkLogLevel.body, (_) async {
      cancel.cancel();
      throw DioException.requestCancelled(
        requestOptions: RequestOptions(),
        reason: null,
      );
    });

    await expectLater(
      dio.get<Object?>('/search', cancelToken: cancel),
      throwsA(isA<DioException>()),
    );

    expect(logs.entries.last, contains('⊘ cancelled GET #'));
  });

  test('none: logs nothing', () async {
    final logs = captureLogs();
    final dio = dioWith(
      NetworkLogLevel.none,
      (_) async => FakeHttpAdapter.json({}),
    );

    await dio.get<Object?>('/items');

    expect(logs.entries, isEmpty);
  });

  test('split in two around a retry, it logs the failed attempt too', () async {
    final logs = captureLogs();
    var calls = 0;
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
    dio
      ..httpClientAdapter = FakeHttpAdapter((request) async {
        if (++calls == 1) {
          throw DioException(
            requestOptions: request,
            type: DioExceptionType.connectionError,
          );
        }
        return FakeHttpAdapter.json({'ok': true});
      })
      ..interceptors.addAll([
        NetworkLogInterceptor(level: NetworkLogLevel.basic, logRequests: false),
        RetryInterceptor(dio, delays: const [Duration.zero]),
        NetworkLogInterceptor(level: NetworkLogLevel.basic, logOutcomes: false),
      ]);

    await dio.get<Object?>('/items');

    final lines = logs.entries;
    expect(lines, hasLength(4));
    expect(lines[0], contains('→ GET #'));
    expect(lines[1], contains('✕ connectionError'));
    expect(lines[2], contains('retry 1'));
    expect(lines[3], contains('← 200 OK'));
  });

  test('cuts long form values to one line', () async {
    final logs = captureLogs();
    final dio = dioWith(
      NetworkLogLevel.body,
      (_) async => FakeHttpAdapter.json({}),
    );

    await dio.post<Object?>(
      '/notes',
      data: FormData.fromMap({'text': 'line one\nline two ${'x' * 500}'}),
    );

    expect(logs.text, contains(r'text: line one\nline two'));
    expect(logs.text, isNot(contains('x' * 400)));
  });
}
