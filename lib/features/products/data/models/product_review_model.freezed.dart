// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_review_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProductReviewModel {

 String get reviewerName; int get rating; String get comment; DateTime get date;
/// Create a copy of ProductReviewModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductReviewModelCopyWith<ProductReviewModel> get copyWith => _$ProductReviewModelCopyWithImpl<ProductReviewModel>(this as ProductReviewModel, _$identity);

  /// Serializes this ProductReviewModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProductReviewModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductReviewModel&&(identical(other.reviewerName, _this.reviewerName) || other.reviewerName == _this.reviewerName)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.comment, _this.comment) || other.comment == _this.comment)&&(identical(other.date, _this.date) || other.date == _this.date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProductReviewModel;
  return Object.hash(runtimeType,_this.reviewerName,_this.rating,_this.comment,_this.date);
}

@override
String toString() {
  final _this = this as ProductReviewModel;
  return 'ProductReviewModel(reviewerName: ${_this.reviewerName}, rating: ${_this.rating}, comment: ${_this.comment}, date: ${_this.date})';
}


}

/// @nodoc
abstract mixin class $ProductReviewModelCopyWith<$Res>  {
  factory $ProductReviewModelCopyWith(ProductReviewModel value, $Res Function(ProductReviewModel) _then) = _$ProductReviewModelCopyWithImpl;
@useResult
$Res call({
 String reviewerName, int rating, String comment, DateTime date
});




}
/// @nodoc
class _$ProductReviewModelCopyWithImpl<$Res>
    implements $ProductReviewModelCopyWith<$Res> {
  _$ProductReviewModelCopyWithImpl(this._self, this._then);

  final ProductReviewModel _self;
  final $Res Function(ProductReviewModel) _then;

/// Create a copy of ProductReviewModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reviewerName = null,Object? rating = null,Object? comment = null,Object? date = null,}) {
  return _then(ProductReviewModel(
reviewerName: null == reviewerName ? _self.reviewerName : reviewerName // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductReviewModel].
extension ProductReviewModelPatterns on ProductReviewModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductReviewModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductReviewModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductReviewModel value)  $default,){
final _that = this;
switch (_that) {
case _ProductReviewModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductReviewModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProductReviewModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String reviewerName,  int rating,  String comment,  DateTime date)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductReviewModel() when $default != null:
return $default(_that.reviewerName,_that.rating,_that.comment,_that.date);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String reviewerName,  int rating,  String comment,  DateTime date)  $default,) {final _that = this;
switch (_that) {
case _ProductReviewModel():
return $default(_that.reviewerName,_that.rating,_that.comment,_that.date);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String reviewerName,  int rating,  String comment,  DateTime date)?  $default,) {final _that = this;
switch (_that) {
case _ProductReviewModel() when $default != null:
return $default(_that.reviewerName,_that.rating,_that.comment,_that.date);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductReviewModel extends ProductReviewModel {
  const _ProductReviewModel({required this.reviewerName, required this.rating, required this.comment, required this.date}): super._();
  factory _ProductReviewModel.fromJson(Map<String, dynamic> json) => _$ProductReviewModelFromJson(json);

@override final  String reviewerName;
@override final  int rating;
@override final  String comment;
@override final  DateTime date;

/// Create a copy of ProductReviewModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductReviewModelCopyWith<_ProductReviewModel> get copyWith => __$ProductReviewModelCopyWithImpl<_ProductReviewModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductReviewModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductReviewModel&&(identical(other.reviewerName, reviewerName) || other.reviewerName == reviewerName)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.date, date) || other.date == date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,reviewerName,rating,comment,date);
}

@override
String toString() {
    return 'ProductReviewModel(reviewerName: $reviewerName, rating: $rating, comment: $comment, date: $date)';
}


}

/// @nodoc
abstract mixin class _$ProductReviewModelCopyWith<$Res> implements $ProductReviewModelCopyWith<$Res> {
  factory _$ProductReviewModelCopyWith(_ProductReviewModel value, $Res Function(_ProductReviewModel) _then) = __$ProductReviewModelCopyWithImpl;
@override @useResult
$Res call({
 String reviewerName, int rating, String comment, DateTime date
});




}
/// @nodoc
class __$ProductReviewModelCopyWithImpl<$Res>
    implements _$ProductReviewModelCopyWith<$Res> {
  __$ProductReviewModelCopyWithImpl(this._self, this._then);

  final _ProductReviewModel _self;
  final $Res Function(_ProductReviewModel) _then;

/// Create a copy of ProductReviewModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reviewerName = null,Object? rating = null,Object? comment = null,Object? date = null,}) {
  return _then(_ProductReviewModel(
reviewerName: null == reviewerName ? _self.reviewerName : reviewerName // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
