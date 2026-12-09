// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notices_view_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticesViewState {

 ReadFilter get readFilter; NoticeCategory? get category; String? get expandedId;/// Notices opened while the Unread filter is on. They become read the
/// moment they open, but stay in the list until the filter changes, so
/// the card does not vanish from under the user's finger.
 Set<String> get keepVisible;
/// Create a copy of NoticesViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesViewStateCopyWith<NoticesViewState> get copyWith => _$NoticesViewStateCopyWithImpl<NoticesViewState>(this as NoticesViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticesViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesViewState&&(identical(other.readFilter, _this.readFilter) || other.readFilter == _this.readFilter)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.expandedId, _this.expandedId) || other.expandedId == _this.expandedId)&&const DeepCollectionEquality().equals(other.keepVisible, _this.keepVisible));
}


@override
int get hashCode {
  final _this = this as NoticesViewState;
  return Object.hash(runtimeType,_this.readFilter,_this.category,_this.expandedId,const DeepCollectionEquality().hash(_this.keepVisible));
}

@override
String toString() {
  final _this = this as NoticesViewState;
  return 'NoticesViewState(readFilter: ${_this.readFilter}, category: ${_this.category}, expandedId: ${_this.expandedId}, keepVisible: ${_this.keepVisible})';
}


}

/// @nodoc
abstract mixin class $NoticesViewStateCopyWith<$Res>  {
  factory $NoticesViewStateCopyWith(NoticesViewState value, $Res Function(NoticesViewState) _then) = _$NoticesViewStateCopyWithImpl;
@useResult
$Res call({
 ReadFilter readFilter, NoticeCategory? category, String? expandedId, Set<String> keepVisible
});




}
/// @nodoc
class _$NoticesViewStateCopyWithImpl<$Res>
    implements $NoticesViewStateCopyWith<$Res> {
  _$NoticesViewStateCopyWithImpl(this._self, this._then);

  final NoticesViewState _self;
  final $Res Function(NoticesViewState) _then;

/// Create a copy of NoticesViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? readFilter = null,Object? category = freezed,Object? expandedId = freezed,Object? keepVisible = null,}) {
  return _then(NoticesViewState(
readFilter: null == readFilter ? _self.readFilter : readFilter // ignore: cast_nullable_to_non_nullable
as ReadFilter,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NoticeCategory?,expandedId: freezed == expandedId ? _self.expandedId : expandedId // ignore: cast_nullable_to_non_nullable
as String?,keepVisible: null == keepVisible ? _self.keepVisible : keepVisible // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticesViewState].
extension NoticesViewStatePatterns on NoticesViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesViewState value)  $default,){
final _that = this;
switch (_that) {
case _NoticesViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesViewState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReadFilter readFilter,  NoticeCategory? category,  String? expandedId,  Set<String> keepVisible)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesViewState() when $default != null:
return $default(_that.readFilter,_that.category,_that.expandedId,_that.keepVisible);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReadFilter readFilter,  NoticeCategory? category,  String? expandedId,  Set<String> keepVisible)  $default,) {final _that = this;
switch (_that) {
case _NoticesViewState():
return $default(_that.readFilter,_that.category,_that.expandedId,_that.keepVisible);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReadFilter readFilter,  NoticeCategory? category,  String? expandedId,  Set<String> keepVisible)?  $default,) {final _that = this;
switch (_that) {
case _NoticesViewState() when $default != null:
return $default(_that.readFilter,_that.category,_that.expandedId,_that.keepVisible);case _:
  return null;

}
}

}

/// @nodoc


class _NoticesViewState extends NoticesViewState {
  const _NoticesViewState({this.readFilter = ReadFilter.all, this.category, this.expandedId,  Set<String> keepVisible = const <String>{}}): _keepVisible = keepVisible,super._();
  

@override@JsonKey() final  ReadFilter readFilter;
@override final  NoticeCategory? category;
@override final  String? expandedId;
/// Notices opened while the Unread filter is on. They become read the
/// moment they open, but stay in the list until the filter changes, so
/// the card does not vanish from under the user's finger.
 final  Set<String> _keepVisible;
/// Notices opened while the Unread filter is on. They become read the
/// moment they open, but stay in the list until the filter changes, so
/// the card does not vanish from under the user's finger.
@override@JsonKey() Set<String> get keepVisible {
  if (_keepVisible is EqualUnmodifiableSetView) return _keepVisible;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_keepVisible);
}


/// Create a copy of NoticesViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesViewStateCopyWith<_NoticesViewState> get copyWith => __$NoticesViewStateCopyWithImpl<_NoticesViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesViewState&&(identical(other.readFilter, readFilter) || other.readFilter == readFilter)&&(identical(other.category, category) || other.category == category)&&(identical(other.expandedId, expandedId) || other.expandedId == expandedId)&&const DeepCollectionEquality().equals(other.keepVisible, _keepVisible));
}


@override
int get hashCode {
    return Object.hash(runtimeType,readFilter,category,expandedId,const DeepCollectionEquality().hash(_keepVisible));
}

@override
String toString() {
    return 'NoticesViewState(readFilter: $readFilter, category: $category, expandedId: $expandedId, keepVisible: $keepVisible)';
}


}

/// @nodoc
abstract mixin class _$NoticesViewStateCopyWith<$Res> implements $NoticesViewStateCopyWith<$Res> {
  factory _$NoticesViewStateCopyWith(_NoticesViewState value, $Res Function(_NoticesViewState) _then) = __$NoticesViewStateCopyWithImpl;
@override @useResult
$Res call({
 ReadFilter readFilter, NoticeCategory? category, String? expandedId, Set<String> keepVisible
});




}
/// @nodoc
class __$NoticesViewStateCopyWithImpl<$Res>
    implements _$NoticesViewStateCopyWith<$Res> {
  __$NoticesViewStateCopyWithImpl(this._self, this._then);

  final _NoticesViewState _self;
  final $Res Function(_NoticesViewState) _then;

/// Create a copy of NoticesViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? readFilter = null,Object? category = freezed,Object? expandedId = freezed,Object? keepVisible = null,}) {
  return _then(_NoticesViewState(
readFilter: null == readFilter ? _self.readFilter : readFilter // ignore: cast_nullable_to_non_nullable
as ReadFilter,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NoticeCategory?,expandedId: freezed == expandedId ? _self.expandedId : expandedId // ignore: cast_nullable_to_non_nullable
as String?,keepVisible: null == keepVisible ? _self._keepVisible : keepVisible // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on
