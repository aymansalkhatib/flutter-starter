import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_starter/core/bloc/event_transformers.dart';
import 'package:flutter_starter/core/pagination/pagination_controller.dart';
import 'package:flutter_starter/core/pagination/pagination_state.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:flutter_starter/features/products/domain/usecases/search_products_use_case.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_event.dart';
import 'package:flutter_starter/features/products/presentation/products_search/bloc/products_search_state.dart';

/// Search as you type, with paged results.
///
/// A Bloc rather than a Cubit because the events need concurrency rules,
/// which only a Bloc's event transformers give:
/// - typing waits for a pause, and a new query cancels the search still
///   running (`debounceRestartable`): no request per keystroke, and never
///   the old query's results on screen;
/// - scrolling asks for the next page many times; extra requests while
///   one runs are dropped (`droppable`).
class ProductsSearchBloc
    extends Bloc<ProductsSearchEvent, ProductsSearchState> {
  ProductsSearchBloc({required this._searchProducts})
    : super(const ProductsSearchState()) {
    on<ProductsSearchQueryChanged>(
      _onQueryChanged,
      transformer: debounceRestartable(debounce),
    );
    on<ProductsSearchNextPageRequested>(
      (event, emit) => _results.loadNextPage(_show(emit)),
      transformer: droppable(),
    );
    on<ProductsSearchRetried>(
      (event, emit) => _results.retry(_show(emit)),
      transformer: droppable(),
    );
  }

  final SearchProductsUseCase _searchProducts;

  /// The pause in typing that starts a search.
  static const Duration debounce = Duration(milliseconds: 350);

  /// Shorter queries search nothing.
  static const int minQueryLength = 2;

  static const int pageSize = 10;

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

  Future<void> _onQueryChanged(
    ProductsSearchQueryChanged event,
    Emitter<ProductsSearchState> emit,
  ) async {
    final query = event.query.trim();
    // The same text (a trailing space, a letter typed and deleted) needs no
    // new search, unless one is still running: restartable cancelled its
    // handler, whose emits are now dropped, so this handler runs it again.
    final unchanged = query == state.query;
    if (unchanged && !_results.state.status.isLoading) return;
    if (!unchanged) emit(state.copyWith(query: query));
    final show = _show(emit);
    _results.reset(show);
    if (query.length < minQueryLength) return;
    await _results.refresh(show);
  }

  PageEmitter<Product> _show(Emitter<ProductsSearchState> emit) =>
      (PaginationState<Product> results) =>
          emit(state.copyWith(results: results));
}
