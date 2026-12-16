import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/domain/page_result.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/pagination/pagination_state.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/domain/usecases/get_products_use_case.dart';
import 'package:flutter_starter/features/products/presentation/products/cubit/products_cubit.dart';
import 'package:flutter_starter/features/products/presentation/products/cubit/products_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/fixtures.dart';

class MockGetProductsUseCase extends Mock implements GetProductsUseCase {}

void main() {
  late MockGetProductsUseCase getProducts;

  final first = Fixtures.productWithId(1);
  final second = Fixtures.productWithId(2);

  Result<PageResult<Product>> page(List<Product> items, {bool more = true}) =>
      Ok(PageResult(items: items, hasMore: more, total: 2));

  void answer(int offset, Result<PageResult<Product>> result) {
    when(
      () => getProducts(
        any(
          that: isA<GetProductsParams>().having(
            (p) => p.offset,
            'offset',
            offset,
          ),
        ),
      ),
    ).thenAnswer((_) async => result);
  }

  setUpAll(() {
    registerFallbackValue(const GetProductsParams(offset: 0, limit: 10));
  });

  setUp(() => getProducts = MockGetProductsUseCase());

  ProductsCubit build() => ProductsCubit(getProducts: getProducts);

  ProductsState state(PaginationState<Product> products) =>
      ProductsState(products: products);

  blocTest<ProductsCubit, ProductsState>(
    'load asks for the first page and shows it',
    setUp: () => answer(0, page([first])),
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [
      state(const PaginationState(status: ViewStatus.loading)),
      state(
        PaginationState(
          status: ViewStatus.success,
          items: [first],
          hasMore: true,
          total: 2,
          pages: 1,
        ),
      ),
    ],
    verify: (_) => verify(
      () => getProducts(
        any(
          that: isA<GetProductsParams>()
              .having((p) => p.offset, 'offset', 0)
              .having((p) => p.limit, 'limit', ProductsCubit.pageSize),
        ),
      ),
    ).called(1),
  );

  blocTest<ProductsCubit, ProductsState>(
    'loadMore appends the next page',
    setUp: () {
      answer(0, page([first]));
      answer(1, page([second], more: false));
    },
    build: build,
    act: (cubit) async {
      await cubit.load();
      await cubit.loadMore();
    },
    skip: 2,
    expect: () => [
      state(
        PaginationState(
          status: ViewStatus.success,
          nextPageStatus: ViewStatus.loading,
          items: [first],
          hasMore: true,
          total: 2,
          pages: 1,
        ),
      ),
      state(
        PaginationState(
          status: ViewStatus.success,
          nextPageStatus: ViewStatus.success,
          items: [first, second],
          total: 2,
          pages: 2,
        ),
      ),
    ],
  );

  blocTest<ProductsCubit, ProductsState>(
    'keeps the products on screen when a refresh fails',
    setUp: () => answer(0, page([first])),
    build: build,
    act: (cubit) async {
      await cubit.load();
      answer(0, const Err(NetworkFailure()));
      await cubit.load();
    },
    skip: 3,
    expect: () => [
      state(
        PaginationState(
          status: ViewStatus.failure,
          items: [first],
          hasMore: true,
          total: 2,
          pages: 1,
          failure: const NetworkFailure(),
        ),
      ),
    ],
  );

  blocTest<ProductsCubit, ProductsState>(
    'retry loads the page that failed',
    setUp: () {
      answer(0, page([first]));
      answer(1, const Err(TimeoutFailure()));
    },
    build: build,
    act: (cubit) async {
      await cubit.load();
      await cubit.loadMore();
      answer(1, page([second], more: false));
      await cubit.retry();
    },
    verify: (cubit) {
      expect(cubit.state.products.items, [first, second]);
      expect(cubit.state.products.nextPageStatus, ViewStatus.success);
    },
  );
}
