// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'navigation_tag.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NavigationTag {

 String get id; String get title; String? get subtitle; String? get description; String? get parentId; int get displayOrder;/// Reachable, but not offered by default: lists show it behind a
/// "More" group. Set on the marked item itself and never inherited; an
/// item under a marked ancestor is extra too ("effectively extra", which
/// `app_core` derives by walking the `parentId` chain).
 bool get extra;
/// Create a copy of NavigationTag
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NavigationTagCopyWith<NavigationTag> get copyWith => _$NavigationTagCopyWithImpl<NavigationTag>(this as NavigationTag, _$identity);

  /// Serializes this NavigationTag to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NavigationTag;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationTag&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.parentId, _this.parentId) || other.parentId == _this.parentId)&&(identical(other.displayOrder, _this.displayOrder) || other.displayOrder == _this.displayOrder)&&(identical(other.extra, _this.extra) || other.extra == _this.extra));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NavigationTag;
  return Object.hash(runtimeType,_this.id,_this.title,_this.subtitle,_this.description,_this.parentId,_this.displayOrder,_this.extra);
}

@override
String toString() {
  final _this = this as NavigationTag;
  return 'NavigationTag(id: ${_this.id}, title: ${_this.title}, subtitle: ${_this.subtitle}, description: ${_this.description}, parentId: ${_this.parentId}, displayOrder: ${_this.displayOrder}, extra: ${_this.extra})';
}


}

/// @nodoc
abstract mixin class $NavigationTagCopyWith<$Res>  {
  factory $NavigationTagCopyWith(NavigationTag value, $Res Function(NavigationTag) _then) = _$NavigationTagCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? subtitle, String? description, String? parentId, int displayOrder, bool extra
});




}
/// @nodoc
class _$NavigationTagCopyWithImpl<$Res>
    implements $NavigationTagCopyWith<$Res> {
  _$NavigationTagCopyWithImpl(this._self, this._then);

  final NavigationTag _self;
  final $Res Function(NavigationTag) _then;

/// Create a copy of NavigationTag
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? subtitle = freezed,Object? description = freezed,Object? parentId = freezed,Object? displayOrder = null,Object? extra = null,}) {
  return _then(NavigationTag(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,displayOrder: null == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int,extra: null == extra ? _self.extra : extra // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NavigationTag].
extension NavigationTagPatterns on NavigationTag {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NavigationTag value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NavigationTag() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NavigationTag value)  $default,){
final _that = this;
switch (_that) {
case _NavigationTag():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NavigationTag value)?  $default,){
final _that = this;
switch (_that) {
case _NavigationTag() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? subtitle,  String? description,  String? parentId,  int displayOrder,  bool extra)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NavigationTag() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.description,_that.parentId,_that.displayOrder,_that.extra);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? subtitle,  String? description,  String? parentId,  int displayOrder,  bool extra)  $default,) {final _that = this;
switch (_that) {
case _NavigationTag():
return $default(_that.id,_that.title,_that.subtitle,_that.description,_that.parentId,_that.displayOrder,_that.extra);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? subtitle,  String? description,  String? parentId,  int displayOrder,  bool extra)?  $default,) {final _that = this;
switch (_that) {
case _NavigationTag() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.description,_that.parentId,_that.displayOrder,_that.extra);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NavigationTag implements NavigationTag {
  const _NavigationTag({required this.id, required this.title, this.subtitle, this.description, this.parentId, this.displayOrder = 0, this.extra = false});
  factory _NavigationTag.fromJson(Map<String, dynamic> json) => _$NavigationTagFromJson(json);

@override final  String id;
@override final  String title;
@override final  String? subtitle;
@override final  String? description;
@override final  String? parentId;
@override@JsonKey() final  int displayOrder;
/// Reachable, but not offered by default: lists show it behind a
/// "More" group. Set on the marked item itself and never inherited; an
/// item under a marked ancestor is extra too ("effectively extra", which
/// `app_core` derives by walking the `parentId` chain).
@override@JsonKey() final  bool extra;

/// Create a copy of NavigationTag
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NavigationTagCopyWith<_NavigationTag> get copyWith => __$NavigationTagCopyWithImpl<_NavigationTag>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NavigationTagToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NavigationTag&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.description, description) || other.description == description)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.displayOrder, displayOrder) || other.displayOrder == displayOrder)&&(identical(other.extra, extra) || other.extra == extra));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,subtitle,description,parentId,displayOrder,extra);
}

@override
String toString() {
    return 'NavigationTag(id: $id, title: $title, subtitle: $subtitle, description: $description, parentId: $parentId, displayOrder: $displayOrder, extra: $extra)';
}


}

/// @nodoc
abstract mixin class _$NavigationTagCopyWith<$Res> implements $NavigationTagCopyWith<$Res> {
  factory _$NavigationTagCopyWith(_NavigationTag value, $Res Function(_NavigationTag) _then) = __$NavigationTagCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? subtitle, String? description, String? parentId, int displayOrder, bool extra
});




}
/// @nodoc
class __$NavigationTagCopyWithImpl<$Res>
    implements _$NavigationTagCopyWith<$Res> {
  __$NavigationTagCopyWithImpl(this._self, this._then);

  final _NavigationTag _self;
  final $Res Function(_NavigationTag) _then;

/// Create a copy of NavigationTag
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? subtitle = freezed,Object? description = freezed,Object? parentId = freezed,Object? displayOrder = null,Object? extra = null,}) {
  return _then(_NavigationTag(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,displayOrder: null == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int,extra: null == extra ? _self.extra : extra // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
