import 'package:flutter_starter/core/pagination/pagination_state.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'products_search_state.freezed.dart';

@freezed
abstract class ProductsSearchState with _$ProductsSearchState {
  const factory ProductsSearchState({
    /// The searched text, trimmed. Shorter than
    /// `ProductsSearchCubit.minQueryLength`: nothing is searched.
    @Default('') String query,

    /// The results, page by page.
    @Default(PaginationState<Product>()) PaginationState<Product> results,
  }) = _ProductsSearchState;
}
