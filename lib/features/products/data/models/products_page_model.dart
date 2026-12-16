import 'package:flutter_starter/core/domain/page_result.dart';
import 'package:flutter_starter/features/products/data/models/product_model.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'products_page_model.freezed.dart';
part 'products_page_model.g.dart';

/// The body of `GET /products?limit=&skip=`:
/// `{"products": [...], "total": 194, "skip": 0, "limit": 10}`.
@freezed
abstract class ProductsPageModel with _$ProductsPageModel {
  const factory ProductsPageModel({
    required List<ProductModel> products,
    required int total,
    required int skip,
    required int limit,
  }) = _ProductsPageModel;

  const ProductsPageModel._();

  factory ProductsPageModel.fromJson(Map<String, dynamic> json) =>
      _$ProductsPageModelFromJson(json);

  PageResult<Product> toEntity() => PageResult(
    items: [for (final product in products) product.toEntity()],
    hasMore: skip + products.length < total,
    total: total,
  );
}
