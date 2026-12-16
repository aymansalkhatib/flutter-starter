// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pagination_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaginationState<T> {

/// The first page: first load, retry and pull-to-refresh.
 ViewStatus get status;/// The following pages.
 ViewStatus get nextPageStatus; List<T> get items; bool get hasMore;/// Size of the whole list, when the API says.
 int? get total;/// Pages loaded: the next request asks for `pages + 1`.
 int get pages;/// From the last page, for cursor-based APIs.
 String? get nextCursor;/// Why the last load failed, the first page or the next one.
 Failure? get failure;
/// Create a copy of PaginationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaginationStateCopyWith<T, PaginationState<T>> get copyWith => _$PaginationStateCopyWithImpl<T, PaginationState<T>>(this as PaginationState<T>, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaginationState<T>;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaginationState<T>&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.nextPageStatus, _this.nextPageStatus) || other.nextPageStatus == _this.nextPageStatus)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.pages, _this.pages) || other.pages == _this.pages)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as PaginationState<T>;
  return Object.hash(runtimeType,_this.status,_this.nextPageStatus,const DeepCollectionEquality().hash(_this.items),_this.hasMore,_this.total,_this.pages,_this.nextCursor,_this.failure);
}

@override
String toString() {
  final _this = this as PaginationState<T>;
  return 'PaginationState<$T>(status: ${_this.status}, nextPageStatus: ${_this.nextPageStatus}, items: ${_this.items}, hasMore: ${_this.hasMore}, total: ${_this.total}, pages: ${_this.pages}, nextCursor: ${_this.nextCursor}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $PaginationStateCopyWith<T,$Res>  {
  factory $PaginationStateCopyWith(PaginationState<T> value, $Res Function(PaginationState<T>) _then) = _$PaginationStateCopyWithImpl;
@useResult
$Res call({
 ViewStatus status, ViewStatus nextPageStatus, List<T> items, bool hasMore, int? total, int pages, String? nextCursor, Failure? failure
});




}
/// @nodoc
class _$PaginationStateCopyWithImpl<T,$Res>
    implements $PaginationStateCopyWith<T, $Res> {
  _$PaginationStateCopyWithImpl(this._self, this._then);

  final PaginationState<T> _self;
  final $Res Function(PaginationState<T>) _then;

/// Create a copy of PaginationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? nextPageStatus = null,Object? items = null,Object? hasMore = null,Object? total = freezed,Object? pages = null,Object? nextCursor = freezed,Object? failure = freezed,}) {
  return _then(PaginationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ViewStatus,nextPageStatus: null == nextPageStatus ? _self.nextPageStatus : nextPageStatus // ignore: cast_nullable_to_non_nullable
as ViewStatus,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<T>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as int,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [PaginationState].
extension PaginationStatePatterns<T> on PaginationState<T> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaginationState<T> value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaginationState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaginationState<T> value)  $default,){
final _that = this;
switch (_that) {
case _PaginationState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaginationState<T> value)?  $default,){
final _that = this;
switch (_that) {
case _PaginationState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ViewStatus status,  ViewStatus nextPageStatus,  List<T> items,  bool hasMore,  int? total,  int pages,  String? nextCursor,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaginationState() when $default != null:
return $default(_that.status,_that.nextPageStatus,_that.items,_that.hasMore,_that.total,_that.pages,_that.nextCursor,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ViewStatus status,  ViewStatus nextPageStatus,  List<T> items,  bool hasMore,  int? total,  int pages,  String? nextCursor,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _PaginationState():
return $default(_that.status,_that.nextPageStatus,_that.items,_that.hasMore,_that.total,_that.pages,_that.nextCursor,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ViewStatus status,  ViewStatus nextPageStatus,  List<T> items,  bool hasMore,  int? total,  int pages,  String? nextCursor,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _PaginationState() when $default != null:
return $default(_that.status,_that.nextPageStatus,_that.items,_that.hasMore,_that.total,_that.pages,_that.nextCursor,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _PaginationState<T> extends PaginationState<T> {
  const _PaginationState({this.status = ViewStatus.initial, this.nextPageStatus = ViewStatus.initial,  List<T> items = const <Never>[], this.hasMore = false, this.total, this.pages = 0, this.nextCursor, this.failure}): _items = items,super._();
  

/// The first page: first load, retry and pull-to-refresh.
@override@JsonKey() final  ViewStatus status;
/// The following pages.
@override@JsonKey() final  ViewStatus nextPageStatus;
 final  List<T> _items;
@override@JsonKey() List<T> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  bool hasMore;
/// Size of the whole list, when the API says.
@override final  int? total;
/// Pages loaded: the next request asks for `pages + 1`.
@override@JsonKey() final  int pages;
/// From the last page, for cursor-based APIs.
@override final  String? nextCursor;
/// Why the last load failed, the first page or the next one.
@override final  Failure? failure;

/// Create a copy of PaginationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaginationStateCopyWith<T, _PaginationState<T>> get copyWith => __$PaginationStateCopyWithImpl<T, _PaginationState<T>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaginationState<T>&&(identical(other.status, status) || other.status == status)&&(identical(other.nextPageStatus, nextPageStatus) || other.nextPageStatus == nextPageStatus)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.total, total) || other.total == total)&&(identical(other.pages, pages) || other.pages == pages)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,nextPageStatus,const DeepCollectionEquality().hash(_items),hasMore,total,pages,nextCursor,failure);
}

@override
String toString() {
    return 'PaginationState<$T>(status: $status, nextPageStatus: $nextPageStatus, items: $items, hasMore: $hasMore, total: $total, pages: $pages, nextCursor: $nextCursor, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$PaginationStateCopyWith<T,$Res> implements $PaginationStateCopyWith<T, $Res> {
  factory _$PaginationStateCopyWith(_PaginationState<T> value, $Res Function(_PaginationState<T>) _then) = __$PaginationStateCopyWithImpl;
@override @useResult
$Res call({
 ViewStatus status, ViewStatus nextPageStatus, List<T> items, bool hasMore, int? total, int pages, String? nextCursor, Failure? failure
});




}
/// @nodoc
class __$PaginationStateCopyWithImpl<T,$Res>
    implements _$PaginationStateCopyWith<T, $Res> {
  __$PaginationStateCopyWithImpl(this._self, this._then);

  final _PaginationState<T> _self;
  final $Res Function(_PaginationState<T>) _then;

/// Create a copy of PaginationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? nextPageStatus = null,Object? items = null,Object? hasMore = null,Object? total = freezed,Object? pages = null,Object? nextCursor = freezed,Object? failure = freezed,}) {
  return _then(_PaginationState<T>(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ViewStatus,nextPageStatus: null == nextPageStatus ? _self.nextPageStatus : nextPageStatus // ignore: cast_nullable_to_non_nullable
as ViewStatus,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<T>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as int,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
