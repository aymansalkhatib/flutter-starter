import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/domain/page_result.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/pagination/pagination_state.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/domain/usecases/search_products_use_case.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_bloc.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_event.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/fixtures.dart';

class MockSearchProductsUseCase extends Mock implements SearchProductsUseCase {}

void main() {
  late MockSearchProductsUseCase search;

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
    () => search(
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

  setUp(() => search = MockSearchProductsUseCase());

  ProductsSearchBloc build() => ProductsSearchBloc(searchProducts: search);

  blocTest<ProductsSearchBloc, ProductsSearchState>(
    'searches once typing pauses, only for the last text',
    setUp: () => answer('phone', page([phone])),
    build: build,
    act: (bloc) => bloc
      ..add(const ProductsSearchEvent.queryChanged('p'))
      ..add(const ProductsSearchEvent.queryChanged('ph'))
      ..add(const ProductsSearchEvent.queryChanged('phone ')),
    wait: pause,
    // Bloc skips a state equal to the current one, so the reset after the
    // query adds nothing.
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
      verify(() => search(any(that: params(query: 'phone')))).called(1);
      verifyNoMoreInteractions(search);
    },
  );

  blocTest<ProductsSearchBloc, ProductsSearchState>(
    'a query shorter than two letters searches nothing',
    build: build,
    act: (bloc) => bloc.add(const ProductsSearchEvent.queryChanged('a')),
    wait: pause,
    expect: () => [const ProductsSearchState(query: 'a')],
    verify: (_) => verifyZeroInteractions(search),
  );

  test('a new query drops the results of the previous one', () async {
    final slowPhone = Completer<Result<PageResult<Product>>>();
    when(
      () => search(any(that: params(query: 'phone'))),
    ).thenAnswer((_) => slowPhone.future);
    answer('charger', page([charger]));
    final bloc = build()..add(const ProductsSearchEvent.queryChanged('phone'));
    await Future<void>.delayed(pause);

    bloc.add(const ProductsSearchEvent.queryChanged('charger'));
    await Future<void>.delayed(pause);
    slowPhone.complete(page([phone]));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.query, 'charger');
    expect(bloc.state.results.items, [charger]);
    await bloc.close();
  });

  test(
    'the same text typed again during a search still gets its results',
    () async {
      // Slow first answer, then the user adds a trailing space.
      final slow = Completer<Result<PageResult<Product>>>();
      var calls = 0;
      when(() => search(any(that: params(query: 'phone')))).thenAnswer((_) {
        calls++;
        return calls == 1 ? slow.future : Future.value(page([phone]));
      });
      final bloc = build()
        ..add(const ProductsSearchEvent.queryChanged('phone'));
      await Future<void>.delayed(pause);
      expect(bloc.state.results.status, ViewStatus.loading);

      bloc.add(const ProductsSearchEvent.queryChanged('phone '));
      await Future<void>.delayed(pause);
      slow.complete(page([phone]));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.results.status, ViewStatus.success);
      expect(bloc.state.results.items, [phone]);
      await bloc.close();
    },
  );

  blocTest<ProductsSearchBloc, ProductsSearchState>(
    'the same text after a finished search searches nothing new',
    setUp: () => answer('phone', page([phone])),
    build: build,
    act: (bloc) async {
      bloc.add(const ProductsSearchEvent.queryChanged('phone'));
      await Future<void>.delayed(pause);
      bloc.add(const ProductsSearchEvent.queryChanged('phone '));
    },
    wait: pause,
    verify: (_) =>
        verify(() => search(any(that: params(query: 'phone')))).called(1),
  );

  blocTest<ProductsSearchBloc, ProductsSearchState>(
    'loads the next page of results',
    setUp: () {
      answer('phone', page([phone], more: true));
      answer('phone', page([charger]), offset: 1);
    },
    build: build,
    act: (bloc) async {
      bloc.add(const ProductsSearchEvent.queryChanged('phone'));
      await Future<void>.delayed(pause);
      bloc.add(const ProductsSearchEvent.nextPageRequested());
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.results.items, [phone, charger]);
      expect(bloc.state.results.hasMore, isFalse);
    },
  );

  blocTest<ProductsSearchBloc, ProductsSearchState>(
    'retries a failed search',
    setUp: () => answer('phone', const Err(NetworkFailure())),
    build: build,
    act: (bloc) async {
      bloc.add(const ProductsSearchEvent.queryChanged('phone'));
      await Future<void>.delayed(pause);
      expect(bloc.state.results.hasFailedEmpty, isTrue);
      answer('phone', page([phone]));
      bloc.add(const ProductsSearchEvent.retried());
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) => expect(bloc.state.results.items, [phone]),
  );
}
