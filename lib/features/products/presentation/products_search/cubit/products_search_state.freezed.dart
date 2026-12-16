// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'products_search_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProductsSearchState {

/// The searched text, trimmed. Shorter than
/// `ProductsSearchCubit.minQueryLength`: nothing is searched.
 String get query;/// The results, page by page.
 PaginationState<Product> get results;
/// Create a copy of ProductsSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductsSearchStateCopyWith<ProductsSearchState> get copyWith => _$ProductsSearchStateCopyWithImpl<ProductsSearchState>(this as ProductsSearchState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProductsSearchState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductsSearchState&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.results, _this.results) || other.results == _this.results));
}


@override
int get hashCode {
  final _this = this as ProductsSearchState;
  return Object.hash(runtimeType,_this.query,_this.results);
}

@override
String toString() {
  final _this = this as ProductsSearchState;
  return 'ProductsSearchState(query: ${_this.query}, results: ${_this.results})';
}


}

/// @nodoc
abstract mixin class $ProductsSearchStateCopyWith<$Res>  {
  factory $ProductsSearchStateCopyWith(ProductsSearchState value, $Res Function(ProductsSearchState) _then) = _$ProductsSearchStateCopyWithImpl;
@useResult
$Res call({
 String query, PaginationState<Product> results
});


$PaginationStateCopyWith<Product, $Res> get results;

}
/// @nodoc
class _$ProductsSearchStateCopyWithImpl<$Res>
    implements $ProductsSearchStateCopyWith<$Res> {
  _$ProductsSearchStateCopyWithImpl(this._self, this._then);

  final ProductsSearchState _self;
  final $Res Function(ProductsSearchState) _then;

/// Create a copy of ProductsSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? results = null,}) {
  return _then(ProductsSearchState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as PaginationState<Product>,
  ));
}
/// Create a copy of ProductsSearchState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationStateCopyWith<Product, $Res> get results {
  
  return $PaginationStateCopyWith<Product, $Res>(_self.results, (value) {
    return _then(_self.copyWith(results: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProductsSearchState].
extension ProductsSearchStatePatterns on ProductsSearchState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductsSearchState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductsSearchState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductsSearchState value)  $default,){
final _that = this;
switch (_that) {
case _ProductsSearchState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductsSearchState value)?  $default,){
final _that = this;
switch (_that) {
case _ProductsSearchState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  PaginationState<Product> results)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductsSearchState() when $default != null:
return $default(_that.query,_that.results);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  PaginationState<Product> results)  $default,) {final _that = this;
switch (_that) {
case _ProductsSearchState():
return $default(_that.query,_that.results);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  PaginationState<Product> results)?  $default,) {final _that = this;
switch (_that) {
case _ProductsSearchState() when $default != null:
return $default(_that.query,_that.results);case _:
  return null;

}
}

}

/// @nodoc


class _ProductsSearchState implements ProductsSearchState {
  const _ProductsSearchState({this.query = '', this.results = const PaginationState<Product>()});
  

/// The searched text, trimmed. Shorter than
/// `ProductsSearchCubit.minQueryLength`: nothing is searched.
@override@JsonKey() final  String query;
/// The results, page by page.
@override@JsonKey() final  PaginationState<Product> results;

/// Create a copy of ProductsSearchState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductsSearchStateCopyWith<_ProductsSearchState> get copyWith => __$ProductsSearchStateCopyWithImpl<_ProductsSearchState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductsSearchState&&(identical(other.query, query) || other.query == query)&&(identical(other.results, results) || other.results == results));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,results);
}

@override
String toString() {
    return 'ProductsSearchState(query: $query, results: $results)';
}


}

/// @nodoc
abstract mixin class _$ProductsSearchStateCopyWith<$Res> implements $ProductsSearchStateCopyWith<$Res> {
  factory _$ProductsSearchStateCopyWith(_ProductsSearchState value, $Res Function(_ProductsSearchState) _then) = __$ProductsSearchStateCopyWithImpl;
@override @useResult
$Res call({
 String query, PaginationState<Product> results
});


@override $PaginationStateCopyWith<Product, $Res> get results;

}
/// @nodoc
class __$ProductsSearchStateCopyWithImpl<$Res>
    implements _$ProductsSearchStateCopyWith<$Res> {
  __$ProductsSearchStateCopyWithImpl(this._self, this._then);

  final _ProductsSearchState _self;
  final $Res Function(_ProductsSearchState) _then;

/// Create a copy of ProductsSearchState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? results = null,}) {
  return _then(_ProductsSearchState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as PaginationState<Product>,
  ));
}

/// Create a copy of ProductsSearchState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationStateCopyWith<Product, $Res> get results {
  
  return $PaginationStateCopyWith<Product, $Res>(_self.results, (value) {
    return _then(_self.copyWith(results: value));
  });
}
}

// dart format on
