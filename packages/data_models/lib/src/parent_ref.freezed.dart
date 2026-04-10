// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'parent_ref.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParentRef {

 String get parentId; int get displayOrder;
/// Create a copy of ParentRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParentRefCopyWith<ParentRef> get copyWith => _$ParentRefCopyWithImpl<ParentRef>(this as ParentRef, _$identity);

  /// Serializes this ParentRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParentRef&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.displayOrder, displayOrder) || other.displayOrder == displayOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,parentId,displayOrder);

@override
String toString() {
  return 'ParentRef(parentId: $parentId, displayOrder: $displayOrder)';
}


}

/// @nodoc
abstract mixin class $ParentRefCopyWith<$Res>  {
  factory $ParentRefCopyWith(ParentRef value, $Res Function(ParentRef) _then) = _$ParentRefCopyWithImpl;
@useResult
$Res call({
 String parentId, int displayOrder
});




}
/// @nodoc
class _$ParentRefCopyWithImpl<$Res>
    implements $ParentRefCopyWith<$Res> {
  _$ParentRefCopyWithImpl(this._self, this._then);

  final ParentRef _self;
  final $Res Function(ParentRef) _then;

/// Create a copy of ParentRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? parentId = null,Object? displayOrder = null,}) {
  return _then(_self.copyWith(
parentId: null == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String,displayOrder: null == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ParentRef].
extension ParentRefPatterns on ParentRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParentRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParentRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParentRef value)  $default,){
final _that = this;
switch (_that) {
case _ParentRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParentRef value)?  $default,){
final _that = this;
switch (_that) {
case _ParentRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String parentId,  int displayOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParentRef() when $default != null:
return $default(_that.parentId,_that.displayOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String parentId,  int displayOrder)  $default,) {final _that = this;
switch (_that) {
case _ParentRef():
return $default(_that.parentId,_that.displayOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String parentId,  int displayOrder)?  $default,) {final _that = this;
switch (_that) {
case _ParentRef() when $default != null:
return $default(_that.parentId,_that.displayOrder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ParentRef implements ParentRef {
  const _ParentRef({required this.parentId, required this.displayOrder});
  factory _ParentRef.fromJson(Map<String, dynamic> json) => _$ParentRefFromJson(json);

@override final  String parentId;
@override final  int displayOrder;

/// Create a copy of ParentRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParentRefCopyWith<_ParentRef> get copyWith => __$ParentRefCopyWithImpl<_ParentRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ParentRefToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParentRef&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.displayOrder, displayOrder) || other.displayOrder == displayOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,parentId,displayOrder);

@override
String toString() {
  return 'ParentRef(parentId: $parentId, displayOrder: $displayOrder)';
}


}

/// @nodoc
abstract mixin class _$ParentRefCopyWith<$Res> implements $ParentRefCopyWith<$Res> {
  factory _$ParentRefCopyWith(_ParentRef value, $Res Function(_ParentRef) _then) = __$ParentRefCopyWithImpl;
@override @useResult
$Res call({
 String parentId, int displayOrder
});




}
/// @nodoc
class __$ParentRefCopyWithImpl<$Res>
    implements _$ParentRefCopyWith<$Res> {
  __$ParentRefCopyWithImpl(this._self, this._then);

  final _ParentRef _self;
  final $Res Function(_ParentRef) _then;

/// Create a copy of ParentRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? parentId = null,Object? displayOrder = null,}) {
  return _then(_ParentRef(
parentId: null == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String,displayOrder: null == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
