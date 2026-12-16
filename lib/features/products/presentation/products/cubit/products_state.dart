import 'package:flutter_starter/core/pagination/pagination_state.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'products_state.freezed.dart';

@freezed
abstract class ProductsState with _$ProductsState {
  const factory ProductsState({
    /// The paginated list, kept by the cubit's `PaginationController`.
    @Default(PaginationState<Product>()) PaginationState<Product> products,
  }) = _ProductsState;
}
