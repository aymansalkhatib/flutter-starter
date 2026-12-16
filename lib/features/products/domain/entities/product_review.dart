import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_review.freezed.dart';

@freezed
abstract class ProductReview with _$ProductReview {
  const factory ProductReview({
    required String reviewerName,
    required int rating,
    required String comment,
    required DateTime date,
  }) = _ProductReview;
}
