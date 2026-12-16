import 'package:freezed_annotation/freezed_annotation.dart';

part 'products_search_event.freezed.dart';

@freezed
sealed class ProductsSearchEvent with _$ProductsSearchEvent {
  /// The text in the search box changed. The bloc waits for a pause in
  /// typing before it searches.
  const factory ProductsSearchEvent.queryChanged(String query) =
      ProductsSearchQueryChanged;

  /// The results were scrolled near their end.
  const factory ProductsSearchEvent.nextPageRequested() =
      ProductsSearchNextPageRequested;

  /// Retry after a failure: the first page or the next one.
  const factory ProductsSearchEvent.retried() = ProductsSearchRetried;
}
