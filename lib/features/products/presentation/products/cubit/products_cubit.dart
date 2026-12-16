import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/safe_emit.dart';
import 'package:flutter_starter/core/pagination/pagination_controller.dart';
import 'package:flutter_starter/core/pagination/pagination_state.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/domain/usecases/get_products_use_case.dart';
import 'package:flutter_starter/features/products/presentation/products/cubit/products_state.dart';

/// The product list, page by page: a `PaginationController` does the work
/// (first page, next pages, stale pages, retries); the cubit only maps
/// pages to the use case and copies each change into its state.
class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit({required GetProductsUseCase getProducts})
    : _products = PaginationController(
        pageSize: pageSize,
        keyOf: (product) => product.id,
        fetchPage: (page) => getProducts(
          GetProductsParams(offset: page.offset, limit: page.limit),
        ),
      ),
      super(const ProductsState());

  final PaginationController<Product> _products;

  static const int pageSize = 10;

  /// First load and pull-to-refresh. Products on screen stay there while
  /// it runs, and after it fails.
  Future<void> load() => _products.refresh(_emit);

  /// The next page. The scroll view calls it often; the controller ignores
  /// calls that cannot load anything.
  Future<void> loadMore() => _products.loadNextPage(_emit);

  /// Repeats what failed: the next page or the first one.
  Future<void> retry() => _products.retry(_emit);

  void _emit(PaginationState<Product> products) =>
      safeEmit(state.copyWith(products: products));
}
