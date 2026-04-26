// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'breadcrumb_ref.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BreadcrumbRef {

 BreadcrumbRefType get type; String get id;
/// Create a copy of BreadcrumbRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BreadcrumbRefCopyWith<BreadcrumbRef> get copyWith => _$BreadcrumbRefCopyWithImpl<BreadcrumbRef>(this as BreadcrumbRef, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BreadcrumbRef&&(identical(other.type, type) || other.type == type)&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,type,id);

@override
String toString() {
  return 'BreadcrumbRef(type: $type, id: $id)';
}


}

/// @nodoc
abstract mixin class $BreadcrumbRefCopyWith<$Res>  {
  factory $BreadcrumbRefCopyWith(BreadcrumbRef value, $Res Function(BreadcrumbRef) _then) = _$BreadcrumbRefCopyWithImpl;
@useResult
$Res call({
 BreadcrumbRefType type, String id
});




}
/// @nodoc
class _$BreadcrumbRefCopyWithImpl<$Res>
    implements $BreadcrumbRefCopyWith<$Res> {
  _$BreadcrumbRefCopyWithImpl(this._self, this._then);

  final BreadcrumbRef _self;
  final $Res Function(BreadcrumbRef) _then;

/// Create a copy of BreadcrumbRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? id = null,}) {
  return _then(_self.copyWith(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as BreadcrumbRefType,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BreadcrumbRef].
extension BreadcrumbRefPatterns on BreadcrumbRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BreadcrumbRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BreadcrumbRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BreadcrumbRef value)  $default,){
final _that = this;
switch (_that) {
case _BreadcrumbRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BreadcrumbRef value)?  $default,){
final _that = this;
switch (_that) {
case _BreadcrumbRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BreadcrumbRefType type,  String id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BreadcrumbRef() when $default != null:
return $default(_that.type,_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BreadcrumbRefType type,  String id)  $default,) {final _that = this;
switch (_that) {
case _BreadcrumbRef():
return $default(_that.type,_that.id);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BreadcrumbRefType type,  String id)?  $default,) {final _that = this;
switch (_that) {
case _BreadcrumbRef() when $default != null:
return $default(_that.type,_that.id);case _:
  return null;

}
}

}

/// @nodoc


class _BreadcrumbRef extends BreadcrumbRef {
  const _BreadcrumbRef({required this.type, required this.id}): super._();
  

@override final  BreadcrumbRefType type;
@override final  String id;

/// Create a copy of BreadcrumbRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BreadcrumbRefCopyWith<_BreadcrumbRef> get copyWith => __$BreadcrumbRefCopyWithImpl<_BreadcrumbRef>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BreadcrumbRef&&(identical(other.type, type) || other.type == type)&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,type,id);

@override
String toString() {
  return 'BreadcrumbRef(type: $type, id: $id)';
}


}

/// @nodoc
abstract mixin class _$BreadcrumbRefCopyWith<$Res> implements $BreadcrumbRefCopyWith<$Res> {
  factory _$BreadcrumbRefCopyWith(_BreadcrumbRef value, $Res Function(_BreadcrumbRef) _then) = __$BreadcrumbRefCopyWithImpl;
@override @useResult
$Res call({
 BreadcrumbRefType type, String id
});




}
/// @nodoc
class __$BreadcrumbRefCopyWithImpl<$Res>
    implements _$BreadcrumbRefCopyWith<$Res> {
  __$BreadcrumbRefCopyWithImpl(this._self, this._then);

  final _BreadcrumbRef _self;
  final $Res Function(_BreadcrumbRef) _then;

/// Create a copy of BreadcrumbRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? id = null,}) {
  return _then(_BreadcrumbRef(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as BreadcrumbRefType,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
