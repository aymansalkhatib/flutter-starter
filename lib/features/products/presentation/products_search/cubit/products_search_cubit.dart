import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/safe_emit.dart';
import 'package:flutter_starter/core/pagination/pagination_controller.dart';
import 'package:flutter_starter/core/pagination/pagination_state.dart';
import 'package:flutter_starter/core/utils/debouncer.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/domain/usecases/search_products_use_case.dart';
import 'package:flutter_starter/features/products/presentation/products_search/cubit/products_search_state.dart';

/// Search as you type, with paged results.
///
/// - typing waits for a pause ([debounce]): no request per keystroke;
/// - a new query resets the `PaginationController`, which drops a page of
///   the old query that arrives late, and the data source cancels the old
///   request: the old query's results never reach the screen;
/// - the controller ignores [loadMore] and [retry] while a page loads, so
///   the scroll view can call them as often as it likes.
class ProductsSearchCubit extends Cubit<ProductsSearchState> {
  ProductsSearchCubit({required this._searchProducts})
    : super(const ProductsSearchState());

  final SearchProductsUseCase _searchProducts;

  /// The pause in typing that starts a search.
  static const Duration debounce = Duration(milliseconds: 350);

  /// Shorter queries search nothing.
  static const int minQueryLength = 2;

  static const int pageSize = 10;

  final Debouncer _debouncer = Debouncer(debounce);

  late final PaginationController<Product> _results = PaginationController(
    pageSize: pageSize,
    keyOf: (product) => product.id,
    fetchPage: (page) => _searchProducts(
      SearchProductsParams(
        query: state.query,
        offset: page.offset,
        limit: page.limit,
      ),
    ),
  );

  /// Called on every keystroke; searches once typing pauses.
  void search(String text) => _debouncer(() => _runSearch(text.trim()));

  /// The next page of results.
  Future<void> loadMore() => _results.loadNextPage(_show);

  /// Repeats what failed: the next page or the first one.
  Future<void> retry() => _results.retry(_show);

  Future<void> _runSearch(String query) async {
    // The same text (a trailing space, a letter typed and deleted): the
    // search on screen, or still running, already answers it.
    if (query == state.query) return;
    safeEmit(state.copyWith(query: query));
    _results.reset(_show);
    if (query.length < minQueryLength) return;
    await _results.refresh(_show);
  }

  void _show(PaginationState<Product> results) =>
      safeEmit(state.copyWith(results: results));

  @override
  Future<void> close() {
    _debouncer.cancel();
    return super.close();
  }
}
