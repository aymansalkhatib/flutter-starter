import 'package:flutter_starter/features/products/domain/entities/product_review.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_review_model.freezed.dart';
part 'product_review_model.g.dart';

/// One entry of a product's `reviews` array.
@freezed
abstract class ProductReviewModel with _$ProductReviewModel {
  const factory ProductReviewModel({
    required String reviewerName,
    required int rating,
    required String comment,
    required DateTime date,
  }) = _ProductReviewModel;

  const ProductReviewModel._();

  factory ProductReviewModel.fromJson(Map<String, dynamic> json) =>
      _$ProductReviewModelFromJson(json);

  ProductReview toEntity() => ProductReview(
    reviewerName: reviewerName,
    rating: rating,
    comment: comment,
    date: date,
  );
}
