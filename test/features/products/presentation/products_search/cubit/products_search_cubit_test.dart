import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/domain/page_result.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/pagination/pagination_state.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/domain/usecases/search_products_use_case.dart';
import 'package:flutter_starter/features/products/presentation/products_search/cubit/products_search_cubit.dart';
import 'package:flutter_starter/features/products/presentation/products_search/cubit/products_search_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/fixtures.dart';

class MockSearchProductsUseCase extends Mock implements SearchProductsUseCase {}

void main() {
  late MockSearchProductsUseCase searchProducts;

  final phone = Fixtures.productWithId(1);
  final charger = Fixtures.productWithId(2);
  const pause = Duration(milliseconds: 400);

  Result<PageResult<Product>> page(List<Product> items, {bool more = false}) =>
      Ok(PageResult(items: items, hasMore: more, total: 2));

  Matcher params({required String query, int offset = 0}) =>
      isA<SearchProductsParams>()
          .having((p) => p.query, 'query', query)
          .having((p) => p.offset, 'offset', offset);

  void answer(
    String query,
    Result<PageResult<Product>> result, {
    int offset = 0,
  }) => when(
    () => searchProducts(
      any(
        that: params(query: query, offset: offset),
      ),
    ),
  ).thenAnswer((_) async => result);

  setUpAll(
    () => registerFallbackValue(
      const SearchProductsParams(query: '', offset: 0, limit: 10),
    ),
  );

  setUp(() => searchProducts = MockSearchProductsUseCase());

  ProductsSearchCubit build() =>
      ProductsSearchCubit(searchProducts: searchProducts);

  blocTest<ProductsSearchCubit, ProductsSearchState>(
    'searches once typing pauses, only for the last text',
    setUp: () => answer('phone', page([phone])),
    build: build,
    act: (cubit) => cubit
      ..search('p')
      ..search('ph')
      ..search('phone '),
    wait: pause,
    // A cubit skips a state equal to the current one, so the reset after
    // the query adds nothing.
    expect: () => [
      const ProductsSearchState(query: 'phone'),
      const ProductsSearchState(
        query: 'phone',
        results: PaginationState(status: ViewStatus.loading),
      ),
      ProductsSearchState(
        query: 'phone',
        results: PaginationState(
          status: ViewStatus.success,
          items: [phone],
          total: 2,
          pages: 1,
        ),
      ),
    ],
    verify: (_) {
      verify(() => searchProducts(any(that: params(query: 'phone')))).called(1);
      verifyNoMoreInteractions(searchProducts);
    },
  );

  blocTest<ProductsSearchCubit, ProductsSearchState>(
    'a query shorter than two letters searches nothing',
    build: build,
    act: (cubit) => cubit.search('a'),
    wait: pause,
    expect: () => [const ProductsSearchState(query: 'a')],
    verify: (_) => verifyZeroInteractions(searchProducts),
  );

  test('a new query drops the results of the previous one', () async {
    final slowPhone = Completer<Result<PageResult<Product>>>();
    when(
      () => searchProducts(any(that: params(query: 'phone'))),
    ).thenAnswer((_) => slowPhone.future);
    answer('charger', page([charger]));
    final cubit = build()..search('phone');
    await Future<void>.delayed(pause);

    cubit.search('charger');
    await Future<void>.delayed(pause);
    slowPhone.complete(page([phone]));
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.query, 'charger');
    expect(cubit.state.results.items, [charger]);
    await cubit.close();
  });

  test(
    'the same text typed again during a search waits for that search',
    () async {
      // Slow answer, then the user adds a trailing space.
      final slow = Completer<Result<PageResult<Product>>>();
      when(
        () => searchProducts(any(that: params(query: 'phone'))),
      ).thenAnswer((_) => slow.future);
      final cubit = build()..search('phone');
      await Future<void>.delayed(pause);
      expect(cubit.state.results.status, ViewStatus.loading);

      cubit.search('phone ');
      await Future<void>.delayed(pause);
      slow.complete(page([phone]));
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.results.status, ViewStatus.success);
      expect(cubit.state.results.items, [phone]);
      verify(() => searchProducts(any(that: params(query: 'phone')))).called(1);
      await cubit.close();
    },
  );

  blocTest<ProductsSearchCubit, ProductsSearchState>(
    'the same text after a finished search searches nothing new',
    setUp: () => answer('phone', page([phone])),
    build: build,
    act: (cubit) async {
      cubit.search('phone');
      await Future<void>.delayed(pause);
      cubit.search('phone ');
    },
    wait: pause,
    verify: (_) => verify(
      () => searchProducts(any(that: params(query: 'phone'))),
    ).called(1),
  );

  blocTest<ProductsSearchCubit, ProductsSearchState>(
    'loads the next page of results',
    setUp: () {
      answer('phone', page([phone], more: true));
      answer('phone', page([charger]), offset: 1);
    },
    build: build,
    act: (cubit) async {
      cubit.search('phone');
      await Future<void>.delayed(pause);
      await cubit.loadMore();
    },
    verify: (cubit) {
      expect(cubit.state.results.items, [phone, charger]);
      expect(cubit.state.results.hasMore, isFalse);
    },
  );

  blocTest<ProductsSearchCubit, ProductsSearchState>(
    'retries a failed search',
    setUp: () => answer('phone', const Err(NetworkFailure())),
    build: build,
    act: (cubit) async {
      cubit.search('phone');
      await Future<void>.delayed(pause);
      expect(cubit.state.results.hasFailedEmpty, isTrue);
      answer('phone', page([phone]));
      await cubit.retry();
    },
    verify: (cubit) => expect(cubit.state.results.items, [phone]),
  );

  test('closing drops a search still waiting for the pause', () async {
    final cubit = build()..search('phone');
    await cubit.close();
    await Future<void>.delayed(pause);

    verifyZeroInteractions(searchProducts);
  });
}
