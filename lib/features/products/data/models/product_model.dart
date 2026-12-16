import 'package:flutter_starter/core/network/asset_url.dart';
import 'package:flutter_starter/features/products/data/models/product_review_model.dart';
import 'package:flutter_starter/features/products/domain/entities/product.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_model.freezed.dart';
part 'product_model.g.dart';

/// A product as `GET /products` returns it (only the fields the app uses).
/// Field names mirror the JSON; [toEntity] maps it into the app's [Product].
@freezed
abstract class ProductModel with _$ProductModel {
  const factory ProductModel({
    required int id,
    required String title,
    required String description,
    required String category,
    required double price,
    required double rating,
    required String thumbnail,
    @Default(<String>[]) List<String> images,
    @Default(<ProductReviewModel>[]) List<ProductReviewModel> reviews,
  }) = _ProductModel;

  const ProductModel._();

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  Product toEntity() => Product(
    id: id,
    title: title,
    description: description,
    category: category,
    price: price,
    rating: rating,
    thumbnailUrl: resolveAssetUrl(thumbnail),
    imageUrls: [for (final image in images) resolveAssetUrl(image)],
    reviews: [for (final review in reviews) review.toEntity()],
  );
}
