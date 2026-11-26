// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'series.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Series {

 String get id; String get title; String? get subtitle; String? get description; List<String> get lectureRefs; String? get parentId; int get displayOrder; List<String> get metaTagIds;/// Reachable, but not offered by default: lists show it behind a
/// "More" group. Set on the marked item itself and never inherited; an
/// item under a marked ancestor is extra too ("effectively extra", which
/// `app_core` derives by walking the `parentId` chain).
 bool get extra;
/// Create a copy of Series
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeriesCopyWith<Series> get copyWith => _$SeriesCopyWithImpl<Series>(this as Series, _$identity);

  /// Serializes this Series to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Series;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Series&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.lectureRefs, _this.lectureRefs)&&(identical(other.parentId, _this.parentId) || other.parentId == _this.parentId)&&(identical(other.displayOrder, _this.displayOrder) || other.displayOrder == _this.displayOrder)&&const DeepCollectionEquality().equals(other.metaTagIds, _this.metaTagIds)&&(identical(other.extra, _this.extra) || other.extra == _this.extra));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Series;
  return Object.hash(runtimeType,_this.id,_this.title,_this.subtitle,_this.description,const DeepCollectionEquality().hash(_this.lectureRefs),_this.parentId,_this.displayOrder,const DeepCollectionEquality().hash(_this.metaTagIds),_this.extra);
}

@override
String toString() {
  final _this = this as Series;
  return 'Series(id: ${_this.id}, title: ${_this.title}, subtitle: ${_this.subtitle}, description: ${_this.description}, lectureRefs: ${_this.lectureRefs}, parentId: ${_this.parentId}, displayOrder: ${_this.displayOrder}, metaTagIds: ${_this.metaTagIds}, extra: ${_this.extra})';
}


}

/// @nodoc
abstract mixin class $SeriesCopyWith<$Res>  {
  factory $SeriesCopyWith(Series value, $Res Function(Series) _then) = _$SeriesCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? subtitle, String? description, List<String> lectureRefs, String? parentId, int displayOrder, List<String> metaTagIds, bool extra
});




}
/// @nodoc
class _$SeriesCopyWithImpl<$Res>
    implements $SeriesCopyWith<$Res> {
  _$SeriesCopyWithImpl(this._self, this._then);

  final Series _self;
  final $Res Function(Series) _then;

/// Create a copy of Series
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? subtitle = freezed,Object? description = freezed,Object? lectureRefs = null,Object? parentId = freezed,Object? displayOrder = null,Object? metaTagIds = null,Object? extra = null,}) {
  return _then(Series(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,lectureRefs: null == lectureRefs ? _self.lectureRefs : lectureRefs // ignore: cast_nullable_to_non_nullable
as List<String>,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,displayOrder: null == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int,metaTagIds: null == metaTagIds ? _self.metaTagIds : metaTagIds // ignore: cast_nullable_to_non_nullable
as List<String>,extra: null == extra ? _self.extra : extra // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Series].
extension SeriesPatterns on Series {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Series value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Series() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Series value)  $default,){
final _that = this;
switch (_that) {
case _Series():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Series value)?  $default,){
final _that = this;
switch (_that) {
case _Series() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? subtitle,  String? description,  List<String> lectureRefs,  String? parentId,  int displayOrder,  List<String> metaTagIds,  bool extra)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Series() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.description,_that.lectureRefs,_that.parentId,_that.displayOrder,_that.metaTagIds,_that.extra);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? subtitle,  String? description,  List<String> lectureRefs,  String? parentId,  int displayOrder,  List<String> metaTagIds,  bool extra)  $default,) {final _that = this;
switch (_that) {
case _Series():
return $default(_that.id,_that.title,_that.subtitle,_that.description,_that.lectureRefs,_that.parentId,_that.displayOrder,_that.metaTagIds,_that.extra);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? subtitle,  String? description,  List<String> lectureRefs,  String? parentId,  int displayOrder,  List<String> metaTagIds,  bool extra)?  $default,) {final _that = this;
switch (_that) {
case _Series() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.description,_that.lectureRefs,_that.parentId,_that.displayOrder,_that.metaTagIds,_that.extra);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Series implements Series {
  const _Series({required this.id, required this.title, this.subtitle, this.description,  List<String> lectureRefs = const [], this.parentId, this.displayOrder = 0,  List<String> metaTagIds = const [], this.extra = false}): _lectureRefs = lectureRefs,_metaTagIds = metaTagIds;
  factory _Series.fromJson(Map<String, dynamic> json) => _$SeriesFromJson(json);

@override final  String id;
@override final  String title;
@override final  String? subtitle;
@override final  String? description;
 final  List<String> _lectureRefs;
@override@JsonKey() List<String> get lectureRefs {
  if (_lectureRefs is EqualUnmodifiableListView) return _lectureRefs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lectureRefs);
}

@override final  String? parentId;
@override@JsonKey() final  int displayOrder;
 final  List<String> _metaTagIds;
@override@JsonKey() List<String> get metaTagIds {
  if (_metaTagIds is EqualUnmodifiableListView) return _metaTagIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_metaTagIds);
}

/// Reachable, but not offered by default: lists show it behind a
/// "More" group. Set on the marked item itself and never inherited; an
/// item under a marked ancestor is extra too ("effectively extra", which
/// `app_core` derives by walking the `parentId` chain).
@override@JsonKey() final  bool extra;

/// Create a copy of Series
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeriesCopyWith<_Series> get copyWith => __$SeriesCopyWithImpl<_Series>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeriesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Series&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.lectureRefs, _lectureRefs)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.displayOrder, displayOrder) || other.displayOrder == displayOrder)&&const DeepCollectionEquality().equals(other.metaTagIds, _metaTagIds)&&(identical(other.extra, extra) || other.extra == extra));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,subtitle,description,const DeepCollectionEquality().hash(_lectureRefs),parentId,displayOrder,const DeepCollectionEquality().hash(_metaTagIds),extra);
}

@override
String toString() {
    return 'Series(id: $id, title: $title, subtitle: $subtitle, description: $description, lectureRefs: $lectureRefs, parentId: $parentId, displayOrder: $displayOrder, metaTagIds: $metaTagIds, extra: $extra)';
}


}

/// @nodoc
abstract mixin class _$SeriesCopyWith<$Res> implements $SeriesCopyWith<$Res> {
  factory _$SeriesCopyWith(_Series value, $Res Function(_Series) _then) = __$SeriesCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? subtitle, String? description, List<String> lectureRefs, String? parentId, int displayOrder, List<String> metaTagIds, bool extra
});




}
/// @nodoc
class __$SeriesCopyWithImpl<$Res>
    implements _$SeriesCopyWith<$Res> {
  __$SeriesCopyWithImpl(this._self, this._then);

  final _Series _self;
  final $Res Function(_Series) _then;

/// Create a copy of Series
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? subtitle = freezed,Object? description = freezed,Object? lectureRefs = null,Object? parentId = freezed,Object? displayOrder = null,Object? metaTagIds = null,Object? extra = null,}) {
  return _then(_Series(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,lectureRefs: null == lectureRefs ? _self._lectureRefs : lectureRefs // ignore: cast_nullable_to_non_nullable
as List<String>,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,displayOrder: null == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int,metaTagIds: null == metaTagIds ? _self._metaTagIds : metaTagIds // ignore: cast_nullable_to_non_nullable
as List<String>,extra: null == extra ? _self.extra : extra // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
