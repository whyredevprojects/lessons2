// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'content_area.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ContentArea {

/// Stored on the device as the listener's choice: never rename one.
 String get id; String get title; List<TopLevelItem> get topLevelItems;
/// Create a copy of ContentArea
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentAreaCopyWith<ContentArea> get copyWith => _$ContentAreaCopyWithImpl<ContentArea>(this as ContentArea, _$identity);

  /// Serializes this ContentArea to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ContentArea;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentArea&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&const DeepCollectionEquality().equals(other.topLevelItems, _this.topLevelItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContentArea;
  return Object.hash(runtimeType,_this.id,_this.title,const DeepCollectionEquality().hash(_this.topLevelItems));
}

@override
String toString() {
  final _this = this as ContentArea;
  return 'ContentArea(id: ${_this.id}, title: ${_this.title}, topLevelItems: ${_this.topLevelItems})';
}


}

/// @nodoc
abstract mixin class $ContentAreaCopyWith<$Res>  {
  factory $ContentAreaCopyWith(ContentArea value, $Res Function(ContentArea) _then) = _$ContentAreaCopyWithImpl;
@useResult
$Res call({
 String id, String title, List<TopLevelItem> topLevelItems
});




}
/// @nodoc
class _$ContentAreaCopyWithImpl<$Res>
    implements $ContentAreaCopyWith<$Res> {
  _$ContentAreaCopyWithImpl(this._self, this._then);

  final ContentArea _self;
  final $Res Function(ContentArea) _then;

/// Create a copy of ContentArea
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? topLevelItems = null,}) {
  return _then(ContentArea(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,topLevelItems: null == topLevelItems ? _self.topLevelItems : topLevelItems // ignore: cast_nullable_to_non_nullable
as List<TopLevelItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [ContentArea].
extension ContentAreaPatterns on ContentArea {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentArea value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentArea() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentArea value)  $default,){
final _that = this;
switch (_that) {
case _ContentArea():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentArea value)?  $default,){
final _that = this;
switch (_that) {
case _ContentArea() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  List<TopLevelItem> topLevelItems)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentArea() when $default != null:
return $default(_that.id,_that.title,_that.topLevelItems);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  List<TopLevelItem> topLevelItems)  $default,) {final _that = this;
switch (_that) {
case _ContentArea():
return $default(_that.id,_that.title,_that.topLevelItems);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  List<TopLevelItem> topLevelItems)?  $default,) {final _that = this;
switch (_that) {
case _ContentArea() when $default != null:
return $default(_that.id,_that.title,_that.topLevelItems);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContentArea implements ContentArea {
  const _ContentArea({required this.id, required this.title,  List<TopLevelItem> topLevelItems = const []}): _topLevelItems = topLevelItems;
  factory _ContentArea.fromJson(Map<String, dynamic> json) => _$ContentAreaFromJson(json);

/// Stored on the device as the listener's choice: never rename one.
@override final  String id;
@override final  String title;
 final  List<TopLevelItem> _topLevelItems;
@override@JsonKey() List<TopLevelItem> get topLevelItems {
  if (_topLevelItems is EqualUnmodifiableListView) return _topLevelItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topLevelItems);
}


/// Create a copy of ContentArea
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentAreaCopyWith<_ContentArea> get copyWith => __$ContentAreaCopyWithImpl<_ContentArea>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContentAreaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentArea&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other.topLevelItems, _topLevelItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,const DeepCollectionEquality().hash(_topLevelItems));
}

@override
String toString() {
    return 'ContentArea(id: $id, title: $title, topLevelItems: $topLevelItems)';
}


}

/// @nodoc
abstract mixin class _$ContentAreaCopyWith<$Res> implements $ContentAreaCopyWith<$Res> {
  factory _$ContentAreaCopyWith(_ContentArea value, $Res Function(_ContentArea) _then) = __$ContentAreaCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, List<TopLevelItem> topLevelItems
});




}
/// @nodoc
class __$ContentAreaCopyWithImpl<$Res>
    implements _$ContentAreaCopyWith<$Res> {
  __$ContentAreaCopyWithImpl(this._self, this._then);

  final _ContentArea _self;
  final $Res Function(_ContentArea) _then;

/// Create a copy of ContentArea
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? topLevelItems = null,}) {
  return _then(_ContentArea(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,topLevelItems: null == topLevelItems ? _self._topLevelItems : topLevelItems // ignore: cast_nullable_to_non_nullable
as List<TopLevelItem>,
  ));
}


}

// dart format on
