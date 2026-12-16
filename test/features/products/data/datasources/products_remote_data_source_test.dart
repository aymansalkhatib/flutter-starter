import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_starter/core/network/api_client.dart';
import 'package:flutter_starter/features/products/data/datasources/products_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_http_adapter.dart';

void main() {
  final pageJson = {
    'products': <Object>[],
    'total': 0,
    'skip': 0,
    'limit': 10,
  };

  test('searches with the query, page size and offset', () async {
    final adapter = FakeHttpAdapter(
      (_) async => FakeHttpAdapter.json(pageJson),
    );
    final source = ProductsRemoteDataSourceImpl(
      ApiClient(Dio()..httpClientAdapter = adapter),
    );

    await source.searchProducts(query: 'phone', offset: 20, limit: 10);

    final uri = adapter.requests.single.uri;
    expect(uri.path, '/auth/products/search');
    expect(uri.queryParameters, {'q': 'phone', 'limit': '10', 'skip': '20'});
  });

  test('a new search cancels the one still running', () async {
    final firstAnswer = Completer<ResponseBody>();
    final adapter = FakeHttpAdapter(
      (request) => request.uri.queryParameters['q'] == 'ph'
          ? firstAnswer.future
          : Future.value(FakeHttpAdapter.json(pageJson)),
    );
    final source = ProductsRemoteDataSourceImpl(
      ApiClient(Dio()..httpClientAdapter = adapter),
    );

    final first = source.searchProducts(query: 'ph', offset: 0, limit: 10);
    final firstOutcome = expectLater(
      first,
      throwsA(
        isA<DioException>().having(
          (error) => error.type,
          'type',
          DioExceptionType.cancel,
        ),
      ),
    );
    await source.searchProducts(query: 'phone', offset: 0, limit: 10);
    await firstOutcome;
    firstAnswer.complete(FakeHttpAdapter.json(pageJson));
  });
}
