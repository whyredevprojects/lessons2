// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'navigation_crumb.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NavigationCrumb {

 String get title; NavigationChild get target;
/// Create a copy of NavigationCrumb
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NavigationCrumbCopyWith<NavigationCrumb> get copyWith => _$NavigationCrumbCopyWithImpl<NavigationCrumb>(this as NavigationCrumb, _$identity);

  /// Serializes this NavigationCrumb to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationCrumb&&(identical(other.title, title) || other.title == title)&&(identical(other.target, target) || other.target == target));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,target);

@override
String toString() {
  return 'NavigationCrumb(title: $title, target: $target)';
}


}

/// @nodoc
abstract mixin class $NavigationCrumbCopyWith<$Res>  {
  factory $NavigationCrumbCopyWith(NavigationCrumb value, $Res Function(NavigationCrumb) _then) = _$NavigationCrumbCopyWithImpl;
@useResult
$Res call({
 String title, NavigationChild target
});


$NavigationChildCopyWith<$Res> get target;

}
/// @nodoc
class _$NavigationCrumbCopyWithImpl<$Res>
    implements $NavigationCrumbCopyWith<$Res> {
  _$NavigationCrumbCopyWithImpl(this._self, this._then);

  final NavigationCrumb _self;
  final $Res Function(NavigationCrumb) _then;

/// Create a copy of NavigationCrumb
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? target = null,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as NavigationChild,
  ));
}
/// Create a copy of NavigationCrumb
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NavigationChildCopyWith<$Res> get target {
  
  return $NavigationChildCopyWith<$Res>(_self.target, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}


/// Adds pattern-matching-related methods to [NavigationCrumb].
extension NavigationCrumbPatterns on NavigationCrumb {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NavigationCrumb value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NavigationCrumb() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NavigationCrumb value)  $default,){
final _that = this;
switch (_that) {
case _NavigationCrumb():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NavigationCrumb value)?  $default,){
final _that = this;
switch (_that) {
case _NavigationCrumb() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  NavigationChild target)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NavigationCrumb() when $default != null:
return $default(_that.title,_that.target);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  NavigationChild target)  $default,) {final _that = this;
switch (_that) {
case _NavigationCrumb():
return $default(_that.title,_that.target);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  NavigationChild target)?  $default,) {final _that = this;
switch (_that) {
case _NavigationCrumb() when $default != null:
return $default(_that.title,_that.target);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NavigationCrumb implements NavigationCrumb {
  const _NavigationCrumb({required this.title, required this.target});
  factory _NavigationCrumb.fromJson(Map<String, dynamic> json) => _$NavigationCrumbFromJson(json);

@override final  String title;
@override final  NavigationChild target;

/// Create a copy of NavigationCrumb
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NavigationCrumbCopyWith<_NavigationCrumb> get copyWith => __$NavigationCrumbCopyWithImpl<_NavigationCrumb>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NavigationCrumbToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NavigationCrumb&&(identical(other.title, title) || other.title == title)&&(identical(other.target, target) || other.target == target));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,target);

@override
String toString() {
  return 'NavigationCrumb(title: $title, target: $target)';
}


}

/// @nodoc
abstract mixin class _$NavigationCrumbCopyWith<$Res> implements $NavigationCrumbCopyWith<$Res> {
  factory _$NavigationCrumbCopyWith(_NavigationCrumb value, $Res Function(_NavigationCrumb) _then) = __$NavigationCrumbCopyWithImpl;
@override @useResult
$Res call({
 String title, NavigationChild target
});


@override $NavigationChildCopyWith<$Res> get target;

}
/// @nodoc
class __$NavigationCrumbCopyWithImpl<$Res>
    implements _$NavigationCrumbCopyWith<$Res> {
  __$NavigationCrumbCopyWithImpl(this._self, this._then);

  final _NavigationCrumb _self;
  final $Res Function(_NavigationCrumb) _then;

/// Create a copy of NavigationCrumb
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? target = null,}) {
  return _then(_NavigationCrumb(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as NavigationChild,
  ));
}

/// Create a copy of NavigationCrumb
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NavigationChildCopyWith<$Res> get target {
  
  return $NavigationChildCopyWith<$Res>(_self.target, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}

// dart format on
