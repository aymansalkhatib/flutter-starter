// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'products_page_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductsPageModel _$ProductsPageModelFromJson(Map<String, dynamic> json) =>
    _ProductsPageModel(
      products: (json['products'] as List<dynamic>)
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toInt(),
      skip: (json['skip'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
    );

Map<String, dynamic> _$ProductsPageModelToJson(_ProductsPageModel instance) =>
    <String, dynamic>{
      'products': instance.products.map((e) => e.toJson()).toList(),
      'total': instance.total,
      'skip': instance.skip,
      'limit': instance.limit,
    };
