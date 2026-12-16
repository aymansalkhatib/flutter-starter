import 'package:dio/dio.dart';
import 'package:flutter_starter/core/network/interceptors/retry_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_http_adapter.dart';

void main() {
  Dio dioFailing({required int times, int status = 0}) {
    var calls = 0;
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
    dio
      ..httpClientAdapter = FakeHttpAdapter((request) async {
        calls++;
        if (calls > times) return FakeHttpAdapter.json({'ok': true});
        if (status != 0) return FakeHttpAdapter.json({}, status: status);
        throw DioException(
          requestOptions: request,
          type: DioExceptionType.connectionError,
        );
      })
      ..interceptors.add(
        RetryInterceptor(dio, delays: const [Duration.zero, Duration.zero]),
      );
    return dio;
  }

  int calls(Dio dio) =>
      (dio.httpClientAdapter as FakeHttpAdapter).requests.length;

  test('retries a GET that lost the connection', () async {
    final dio = dioFailing(times: 2);

    final response = await dio.get<Object?>('/items');

    expect(response.statusCode, 200);
    expect(calls(dio), 3);
  });

  test('retries a GET while the server is unavailable (503)', () async {
    final dio = dioFailing(times: 1, status: 503);

    final response = await dio.get<Object?>('/items');

    expect(response.statusCode, 200);
  });

  test('gives up after the configured attempts', () async {
    final dio = dioFailing(times: 5);

    await expectLater(dio.get<Object?>('/items'), throwsA(isA<DioException>()));
    expect(calls(dio), 3);
  });

  test('never repeats a POST', () async {
    final dio = dioFailing(times: 1);

    await expectLater(
      dio.post<Object?>('/orders', data: {'item': 1}),
      throwsA(isA<DioException>()),
    );
    expect(calls(dio), 1);
  });
}
