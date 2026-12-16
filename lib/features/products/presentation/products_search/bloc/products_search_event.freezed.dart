// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'products_search_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProductsSearchEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductsSearchEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProductsSearchEvent()';
}


}

/// @nodoc
class $ProductsSearchEventCopyWith<$Res>  {
$ProductsSearchEventCopyWith(ProductsSearchEvent _, $Res Function(ProductsSearchEvent) __);
}


/// Adds pattern-matching-related methods to [ProductsSearchEvent].
extension ProductsSearchEventPatterns on ProductsSearchEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ProductsSearchQueryChanged value)?  queryChanged,TResult Function( ProductsSearchNextPageRequested value)?  nextPageRequested,TResult Function( ProductsSearchRetried value)?  retried,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ProductsSearchQueryChanged() when queryChanged != null:
return queryChanged(_that);case ProductsSearchNextPageRequested() when nextPageRequested != null:
return nextPageRequested(_that);case ProductsSearchRetried() when retried != null:
return retried(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ProductsSearchQueryChanged value)  queryChanged,required TResult Function( ProductsSearchNextPageRequested value)  nextPageRequested,required TResult Function( ProductsSearchRetried value)  retried,}){
final _that = this;
switch (_that) {
case ProductsSearchQueryChanged():
return queryChanged(_that);case ProductsSearchNextPageRequested():
return nextPageRequested(_that);case ProductsSearchRetried():
return retried(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ProductsSearchQueryChanged value)?  queryChanged,TResult? Function( ProductsSearchNextPageRequested value)?  nextPageRequested,TResult? Function( ProductsSearchRetried value)?  retried,}){
final _that = this;
switch (_that) {
case ProductsSearchQueryChanged() when queryChanged != null:
return queryChanged(_that);case ProductsSearchNextPageRequested() when nextPageRequested != null:
return nextPageRequested(_that);case ProductsSearchRetried() when retried != null:
return retried(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String query)?  queryChanged,TResult Function()?  nextPageRequested,TResult Function()?  retried,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ProductsSearchQueryChanged() when queryChanged != null:
return queryChanged(_that.query);case ProductsSearchNextPageRequested() when nextPageRequested != null:
return nextPageRequested();case ProductsSearchRetried() when retried != null:
return retried();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String query)  queryChanged,required TResult Function()  nextPageRequested,required TResult Function()  retried,}) {final _that = this;
switch (_that) {
case ProductsSearchQueryChanged():
return queryChanged(_that.query);case ProductsSearchNextPageRequested():
return nextPageRequested();case ProductsSearchRetried():
return retried();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String query)?  queryChanged,TResult? Function()?  nextPageRequested,TResult? Function()?  retried,}) {final _that = this;
switch (_that) {
case ProductsSearchQueryChanged() when queryChanged != null:
return queryChanged(_that.query);case ProductsSearchNextPageRequested() when nextPageRequested != null:
return nextPageRequested();case ProductsSearchRetried() when retried != null:
return retried();case _:
  return null;

}
}

}

/// @nodoc


class ProductsSearchQueryChanged implements ProductsSearchEvent {
  const ProductsSearchQueryChanged(this.query);
  

 final  String query;

/// Create a copy of ProductsSearchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductsSearchQueryChangedCopyWith<ProductsSearchQueryChanged> get copyWith => _$ProductsSearchQueryChangedCopyWithImpl<ProductsSearchQueryChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductsSearchQueryChanged&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'ProductsSearchEvent.queryChanged(query: $query)';
}


}

/// @nodoc
abstract mixin class $ProductsSearchQueryChangedCopyWith<$Res> implements $ProductsSearchEventCopyWith<$Res> {
  factory $ProductsSearchQueryChangedCopyWith(ProductsSearchQueryChanged value, $Res Function(ProductsSearchQueryChanged) _then) = _$ProductsSearchQueryChangedCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class _$ProductsSearchQueryChangedCopyWithImpl<$Res>
    implements $ProductsSearchQueryChangedCopyWith<$Res> {
  _$ProductsSearchQueryChangedCopyWithImpl(this._self, this._then);

  final ProductsSearchQueryChanged _self;
  final $Res Function(ProductsSearchQueryChanged) _then;

/// Create a copy of ProductsSearchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(ProductsSearchQueryChanged(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ProductsSearchNextPageRequested implements ProductsSearchEvent {
  const ProductsSearchNextPageRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductsSearchNextPageRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProductsSearchEvent.nextPageRequested()';
}


}




/// @nodoc


class ProductsSearchRetried implements ProductsSearchEvent {
  const ProductsSearchRetried();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductsSearchRetried);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProductsSearchEvent.retried()';
}


}




// dart format on
