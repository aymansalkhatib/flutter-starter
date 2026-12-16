import 'package:dio/dio.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/domain/page_result.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/error/exceptions.dart';
import 'package:flutter_starter/features/products/data/datasources/products_local_data_source.dart';
import 'package:flutter_starter/features/products/data/datasources/products_remote_data_source.dart';
import 'package:flutter_starter/features/products/data/models/products_page_model.dart';
import 'package:flutter_starter/features/products/data/repositories/products_repository_impl.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fixtures.dart';

class MockRemote extends Mock implements ProductsRemoteDataSource {}

class MockLocal extends Mock implements ProductsLocalDataSource {}

void main() {
  late MockRemote remote;
  late MockLocal local;
  late ProductsRepositoryImpl repository;

  final offline = DioException(
    requestOptions: RequestOptions(path: '/products'),
    type: DioExceptionType.connectionError,
  );
  final firstPage = Fixtures.pageModel(skip: 0, total: 25);

  Matcher isPage({required int count, required bool hasMore}) =>
      isA<Ok<PageResult<Product>>>()
          .having((ok) => ok.value.items.length, 'items', count)
          .having((ok) => ok.value.hasMore, 'hasMore', hasMore);

  setUpAll(() => registerFallbackValue(firstPage));

  setUp(() {
    remote = MockRemote();
    local = MockLocal();
    repository = ProductsRepositoryImpl(remote: remote, local: local);
    when(() => local.saveFirstPage(any())).thenAnswer((_) async {});
  });

  group('getProducts', () {
    test('returns the first page and caches it', () async {
      when(
        () => remote.fetchProducts(offset: 0, limit: 10),
      ).thenAnswer((_) async => firstPage);

      final result = await repository.getProducts(offset: 0, limit: 10);

      expect(result, isPage(count: 1, hasMore: true));
      verify(() => local.saveFirstPage(firstPage)).called(1);
    });

    test('says when the last page is reached', () async {
      when(
        () => remote.fetchProducts(offset: 24, limit: 10),
      ).thenAnswer((_) async => Fixtures.pageModel(skip: 24, total: 25));

      final result = await repository.getProducts(offset: 24, limit: 10);

      expect(result, isPage(count: 1, hasMore: false));
      verifyNever(() => local.saveFirstPage(any()));
    });

    test('still succeeds when the cache cannot be written', () async {
      when(
        () => remote.fetchProducts(offset: 0, limit: 10),
      ).thenAnswer((_) async => firstPage);
      when(
        () => local.saveFirstPage(any()),
      ).thenThrow(const CacheException('disk full'));

      final result = await repository.getProducts(offset: 0, limit: 10);

      expect(result, isPage(count: 1, hasMore: true));
    });

    test('serves the cached first page when offline', () async {
      when(
        () => remote.fetchProducts(offset: 0, limit: 10),
      ).thenThrow(offline);
      when(() => local.readFirstPage()).thenReturn(firstPage);

      final result = await repository.getProducts(offset: 0, limit: 10);

      expect(result, isPage(count: 1, hasMore: true));
    });

    test('fails when offline with nothing usable cached', () async {
      when(
        () => remote.fetchProducts(offset: 0, limit: 10),
      ).thenThrow(offline);
      when(
        () => local.readFirstPage(),
      ).thenThrow(const FormatException('corrupt'));

      final result = await repository.getProducts(offset: 0, limit: 10);

      expect(result, const Err<PageResult<Product>>(NetworkFailure()));
    });

    test('later pages need the network', () async {
      when(
        () => remote.fetchProducts(offset: 10, limit: 10),
      ).thenThrow(offline);
      when(() => local.readFirstPage()).thenReturn(firstPage);

      final result = await repository.getProducts(offset: 10, limit: 10);

      expect(result, const Err<PageResult<Product>>(NetworkFailure()));
    });
  });

  group('getProduct', () {
    test('falls back to the cached copy when offline', () async {
      when(() => remote.fetchProduct(1)).thenThrow(offline);
      when(() => local.readFirstPage()).thenReturn(firstPage);

      final result = await repository.getProduct(1);

      expect(result, isA<Ok<Product>>());
    });

    test('fails when offline and the product is not cached', () async {
      when(() => remote.fetchProduct(99)).thenThrow(offline);
      when(() => local.readFirstPage()).thenReturn(firstPage);

      final result = await repository.getProduct(99);

      expect(result, const Err<Product>(NetworkFailure()));
    });
  });

  test('maps the API page into the app page', () {
    final page = ProductsPageModel(
      products: [Fixtures.productModel],
      total: 1,
      skip: 0,
      limit: 10,
    ).toEntity();

    expect(page.items.single, Fixtures.product);
    expect(page.hasMore, isFalse);
    expect(page.total, 1);
  });
}
