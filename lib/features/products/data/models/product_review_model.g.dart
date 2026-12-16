// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_review_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductReviewModel _$ProductReviewModelFromJson(Map<String, dynamic> json) =>
    _ProductReviewModel(
      reviewerName: json['reviewerName'] as String,
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String,
      date: DateTime.parse(json['date'] as String),
    );

Map<String, dynamic> _$ProductReviewModelToJson(_ProductReviewModel instance) =>
    <String, dynamic>{
      'reviewerName': instance.reviewerName,
      'rating': instance.rating,
      'comment': instance.comment,
      'date': instance.date.toIso8601String(),
    };
