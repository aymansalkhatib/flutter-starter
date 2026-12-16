import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:flutter_starter/core/domain/page_result.dart';
import 'package:flutter_starter/core/domain/result.dart';
import 'package:flutter_starter/core/pagination/page_request.dart';
import 'package:flutter_starter/core/pagination/pagination_state.dart';

/// Loads one page; [PaginationController] builds the request.
typedef PageFetcher<T> = Future<Result<PageResult<T>>> Function(
  PageRequest request,
);

/// Receives every new [PaginationState]: a cubit passes
/// `(page) => safeEmit(state.copyWith(products: page))`, a bloc handler
/// `(page) => emit(state.copyWith(results: page))`.
typedef PageEmitter<T> = void Function(PaginationState<T> state);

/// Loads a list page by page for a cubit or a bloc and keeps its
/// [PaginationState]: the items, the status of the first page and of the
/// next one, whether more exist, and why the last load failed.
///
/// ```dart
/// class ProductsCubit extends Cubit<ProductsState> {
///   ProductsCubit({required GetProductsUseCase getProducts})
///     : _products = PaginationController(
///         pageSize: 20,
///         keyOf: (product) => product.id,
///         fetchPage: (page) => getProducts(
///           GetProductsParams(offset: page.offset, limit: page.limit),
///         ),
///       ),
///       super(const ProductsState());
///
///   final PaginationController<Product> _products;
///
///   Future<void> load() => _products.refresh(_emit);       // first page
///   Future<void> loadMore() => _products.loadNextPage(_emit);
///   Future<void> retry() => _products.retry(_emit);
///
///   void _emit(PaginationState<Product> products) =>
///       safeEmit(state.copyWith(products: products));
/// }
/// ```
///
/// What it takes care of:
/// - [refresh] keeps the items on screen while it runs and after it fails
///   (pull-to-refresh never blanks the list);
/// - [loadNextPage] ignores calls while a page loads, after the last page,
///   before the first one and after a failure, so the scroll view can call
///   it as often as it likes; [retry] repeats what failed;
/// - a page that arrives after a [refresh] or [reset] started is dropped,
///   so a new search never shows the old query's results;
/// - [keyOf] drops items a page repeats (the list moved on the server);
/// - a cancelled request (`CancelledFailure`) shows no error;
/// - [update] edits the loaded items (remove a deleted one) with no reload.
class PaginationController<T> {
  PaginationController({
    required this._fetchPage,
    this.pageSize = 20,
    this.keyOf,
  });

  final PageFetcher<T> _fetchPage;

  /// Items per page.
  final int pageSize;

  /// Identifies an item, to drop duplicates when appending a page.
  final Object Function(T item)? keyOf;

  PaginationState<T> _state = PaginationState<T>();

  /// Bumped by [refresh] and [reset]: a page loaded under an older value
  /// arrives too late and is dropped.
  int _generation = 0;

  PaginationState<T> get state => _state;

  /// Loads the first page: first load, retry, pull-to-refresh. Ignored
  /// while the first page is loading.
  Future<void> refresh(PageEmitter<T> emit) async {
    if (_state.status.isLoading) return;
    final generation = ++_generation;
    _set(
      emit,
      _state.copyWith(
        status: ViewStatus.loading,
        nextPageStatus: ViewStatus.initial,
        failure: null,
      ),
    );
    final result = await _fetchPage(
      PageRequest(page: 1, offset: 0, limit: pageSize),
    );
    if (generation != _generation) return;
    switch (result) {
      case Ok(:final value):
        _set(
          emit,
          PaginationState<T>(
            status: ViewStatus.success,
            items: _append(const [], value.items),
            hasMore: value.hasMore && value.items.isNotEmpty,
            total: value.total,
            pages: 1,
            nextCursor: value.nextCursor,
          ),
        );
      case Err(failure: CancelledFailure()):
        _set(emit, _state.copyWith(status: _restingStatus));
      case Err(:final failure):
        _set(
          emit,
          _state.copyWith(status: ViewStatus.failure, failure: failure),
        );
    }
  }

  /// Appends the next page. Ignored while any page loads, when there is no
  /// more, before the first page loaded, and after the next page failed
  /// (until [retry]).
  Future<void> loadNextPage(PageEmitter<T> emit) async {
    final ready =
        _state.status.isSuccess &&
        _state.hasMore &&
        !_state.nextPageStatus.isLoading &&
        !_state.nextPageStatus.isFailure;
    if (!ready) return;
    final generation = _generation;
    _set(
      emit,
      _state.copyWith(nextPageStatus: ViewStatus.loading, failure: null),
    );
    final result = await _fetchPage(
      PageRequest(
        page: _state.pages + 1,
        offset: _state.items.length,
        limit: pageSize,
        cursor: _state.nextCursor,
      ),
    );
    if (generation != _generation) return;
    switch (result) {
      case Ok(:final value):
        _set(
          emit,
          _state.copyWith(
            nextPageStatus: ViewStatus.success,
            items: _append(_state.items, value.items),
            hasMore: value.hasMore && value.items.isNotEmpty,
            total: value.total ?? _state.total,
            pages: _state.pages + 1,
            nextCursor: value.nextCursor,
          ),
        );
      case Err(failure: CancelledFailure()):
        _set(emit, _state.copyWith(nextPageStatus: ViewStatus.initial));
      case Err(:final failure):
        _set(
          emit,
          _state.copyWith(nextPageStatus: ViewStatus.failure, failure: failure),
        );
    }
  }

  /// Repeats what failed: the next page if it did, else the first page.
  Future<void> retry(PageEmitter<T> emit) {
    if (_state.nextPageStatus.isFailure) {
      _state = _state.copyWith(nextPageStatus: ViewStatus.initial);
      return loadNextPage(emit);
    }
    return refresh(emit);
  }

  /// Back to an empty list, for a new query or filter. A page still
  /// loading is dropped when it arrives.
  void reset(PageEmitter<T> emit) {
    _generation++;
    _set(emit, PaginationState<T>());
  }

  /// Changes the loaded items without a reload: remove a deleted item,
  /// replace an edited one.
  void update(PageEmitter<T> emit, List<T> Function(List<T> items) change) =>
      _set(emit, _state.copyWith(items: change(_state.items)));

  ViewStatus get _restingStatus =>
      _state.items.isEmpty ? ViewStatus.initial : ViewStatus.success;

  List<T> _append(List<T> items, List<T> page) {
    final key = keyOf;
    if (key == null) return [...items, ...page];
    final seen = {for (final item in items) key(item)};
    return [
      ...items,
      for (final item in page)
        if (seen.add(key(item))) item,
    ];
  }

  void _set(PageEmitter<T> emit, PaginationState<T> next) {
    _state = next;
    emit(next);
  }
}
