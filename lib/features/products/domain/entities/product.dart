import 'package:flutter_starter/features/products/domain/entities/product_review.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';

/// A product as the app uses it. Shaped for the UI, not for the API: the
/// data layer maps `ProductModel` into it.
@freezed
abstract class Product with _$Product {
  const factory Product({
    required int id,
    required String title,
    required String description,
    required String category,
    required double price,
    required double rating,
    required String thumbnailUrl,
    @Default(<String>[]) List<String> imageUrls,
    @Default(<ProductReview>[]) List<ProductReview> reviews,
  }) = _Product;
}
