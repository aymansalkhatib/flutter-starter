import 'package:flutter_starter/core/bloc/view_status.dart';
import 'package:flutter_starter/core/domain/failure.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'pagination_state.freezed.dart';

/// A list loaded page by page, kept by `PaginationController` and copied
/// into the screen state (`ProductsState.products`).
///
/// Widgets pick their view from it:
/// - [isFirstLoad]: the skeleton;
/// - items not empty: the list, with `AppLoadMoreFooter(status:
///   nextPageStatus)` at the end;
/// - [isEmpty]: the empty view;
/// - [hasFailedEmpty]: the failure view with a retry.
@freezed
abstract class PaginationState<T> with _$PaginationState<T> {
  const factory PaginationState({
    /// The first page: first load, retry and pull-to-refresh.
    @Default(ViewStatus.initial) ViewStatus status,

    /// The following pages.
    @Default(ViewStatus.initial) ViewStatus nextPageStatus,
    @Default(<Never>[]) List<T> items,
    @Default(false) bool hasMore,

    /// Size of the whole list, when the API says.
    int? total,

    /// Pages loaded: the next request asks for `pages + 1`.
    @Default(0) int pages,

    /// From the last page, for cursor-based APIs.
    String? nextCursor,

    /// Why the last load failed, the first page or the next one.
    Failure? failure,
  }) = _PaginationState<T>;

  const PaginationState._();

  /// Nothing to show yet.
  bool get isFirstLoad =>
      items.isEmpty && (status.isInitial || status.isLoading);

  /// Loaded, and there is nothing.
  bool get isEmpty => status.isSuccess && items.isEmpty;

  /// The first page failed and there is nothing to show.
  bool get hasFailedEmpty => status.isFailure && items.isEmpty;
}
