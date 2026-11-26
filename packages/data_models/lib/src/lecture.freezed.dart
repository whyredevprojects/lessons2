// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lecture.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Lecture {

 String get id; String get title; String? get subtitle; String? get description; double get durationSeconds; List<MediaRepresentation> get representations; List<Resource> get resources; String? get parentId; int get displayOrder; List<String> get metaTagIds;/// Reachable, but not offered by default: lists show it behind a
/// "More" group. Set on the marked item itself and never inherited; an
/// item under a marked ancestor is extra too ("effectively extra", which
/// `app_core` derives by walking the `parentId` chain).
 bool get extra;
/// Create a copy of Lecture
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LectureCopyWith<Lecture> get copyWith => _$LectureCopyWithImpl<Lecture>(this as Lecture, _$identity);

  /// Serializes this Lecture to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Lecture;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Lecture&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.durationSeconds, _this.durationSeconds) || other.durationSeconds == _this.durationSeconds)&&const DeepCollectionEquality().equals(other.representations, _this.representations)&&const DeepCollectionEquality().equals(other.resources, _this.resources)&&(identical(other.parentId, _this.parentId) || other.parentId == _this.parentId)&&(identical(other.displayOrder, _this.displayOrder) || other.displayOrder == _this.displayOrder)&&const DeepCollectionEquality().equals(other.metaTagIds, _this.metaTagIds)&&(identical(other.extra, _this.extra) || other.extra == _this.extra));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Lecture;
  return Object.hash(runtimeType,_this.id,_this.title,_this.subtitle,_this.description,_this.durationSeconds,const DeepCollectionEquality().hash(_this.representations),const DeepCollectionEquality().hash(_this.resources),_this.parentId,_this.displayOrder,const DeepCollectionEquality().hash(_this.metaTagIds),_this.extra);
}

@override
String toString() {
  final _this = this as Lecture;
  return 'Lecture(id: ${_this.id}, title: ${_this.title}, subtitle: ${_this.subtitle}, description: ${_this.description}, durationSeconds: ${_this.durationSeconds}, representations: ${_this.representations}, resources: ${_this.resources}, parentId: ${_this.parentId}, displayOrder: ${_this.displayOrder}, metaTagIds: ${_this.metaTagIds}, extra: ${_this.extra})';
}


}

/// @nodoc
abstract mixin class $LectureCopyWith<$Res>  {
  factory $LectureCopyWith(Lecture value, $Res Function(Lecture) _then) = _$LectureCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? subtitle, String? description, double durationSeconds, List<MediaRepresentation> representations, List<Resource> resources, String? parentId, int displayOrder, List<String> metaTagIds, bool extra
});




}
/// @nodoc
class _$LectureCopyWithImpl<$Res>
    implements $LectureCopyWith<$Res> {
  _$LectureCopyWithImpl(this._self, this._then);

  final Lecture _self;
  final $Res Function(Lecture) _then;

/// Create a copy of Lecture
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? subtitle = freezed,Object? description = freezed,Object? durationSeconds = null,Object? representations = null,Object? resources = null,Object? parentId = freezed,Object? displayOrder = null,Object? metaTagIds = null,Object? extra = null,}) {
  return _then(Lecture(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as double,representations: null == representations ? _self.representations : representations // ignore: cast_nullable_to_non_nullable
as List<MediaRepresentation>,resources: null == resources ? _self.resources : resources // ignore: cast_nullable_to_non_nullable
as List<Resource>,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,displayOrder: null == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int,metaTagIds: null == metaTagIds ? _self.metaTagIds : metaTagIds // ignore: cast_nullable_to_non_nullable
as List<String>,extra: null == extra ? _self.extra : extra // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Lecture].
extension LecturePatterns on Lecture {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Lecture value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Lecture() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Lecture value)  $default,){
final _that = this;
switch (_that) {
case _Lecture():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Lecture value)?  $default,){
final _that = this;
switch (_that) {
case _Lecture() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? subtitle,  String? description,  double durationSeconds,  List<MediaRepresentation> representations,  List<Resource> resources,  String? parentId,  int displayOrder,  List<String> metaTagIds,  bool extra)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Lecture() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.description,_that.durationSeconds,_that.representations,_that.resources,_that.parentId,_that.displayOrder,_that.metaTagIds,_that.extra);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? subtitle,  String? description,  double durationSeconds,  List<MediaRepresentation> representations,  List<Resource> resources,  String? parentId,  int displayOrder,  List<String> metaTagIds,  bool extra)  $default,) {final _that = this;
switch (_that) {
case _Lecture():
return $default(_that.id,_that.title,_that.subtitle,_that.description,_that.durationSeconds,_that.representations,_that.resources,_that.parentId,_that.displayOrder,_that.metaTagIds,_that.extra);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? subtitle,  String? description,  double durationSeconds,  List<MediaRepresentation> representations,  List<Resource> resources,  String? parentId,  int displayOrder,  List<String> metaTagIds,  bool extra)?  $default,) {final _that = this;
switch (_that) {
case _Lecture() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.description,_that.durationSeconds,_that.representations,_that.resources,_that.parentId,_that.displayOrder,_that.metaTagIds,_that.extra);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Lecture implements Lecture {
  const _Lecture({required this.id, required this.title, this.subtitle, this.description, required this.durationSeconds,  List<MediaRepresentation> representations = const [],  List<Resource> resources = const [], this.parentId, this.displayOrder = 0,  List<String> metaTagIds = const [], this.extra = false}): _representations = representations,_resources = resources,_metaTagIds = metaTagIds;
  factory _Lecture.fromJson(Map<String, dynamic> json) => _$LectureFromJson(json);

@override final  String id;
@override final  String title;
@override final  String? subtitle;
@override final  String? description;
@override final  double durationSeconds;
 final  List<MediaRepresentation> _representations;
@override@JsonKey() List<MediaRepresentation> get representations {
  if (_representations is EqualUnmodifiableListView) return _representations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_representations);
}

 final  List<Resource> _resources;
@override@JsonKey() List<Resource> get resources {
  if (_resources is EqualUnmodifiableListView) return _resources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_resources);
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

/// Create a copy of Lecture
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LectureCopyWith<_Lecture> get copyWith => __$LectureCopyWithImpl<_Lecture>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LectureToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Lecture&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.description, description) || other.description == description)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&const DeepCollectionEquality().equals(other.representations, _representations)&&const DeepCollectionEquality().equals(other.resources, _resources)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.displayOrder, displayOrder) || other.displayOrder == displayOrder)&&const DeepCollectionEquality().equals(other.metaTagIds, _metaTagIds)&&(identical(other.extra, extra) || other.extra == extra));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,subtitle,description,durationSeconds,const DeepCollectionEquality().hash(_representations),const DeepCollectionEquality().hash(_resources),parentId,displayOrder,const DeepCollectionEquality().hash(_metaTagIds),extra);
}

@override
String toString() {
    return 'Lecture(id: $id, title: $title, subtitle: $subtitle, description: $description, durationSeconds: $durationSeconds, representations: $representations, resources: $resources, parentId: $parentId, displayOrder: $displayOrder, metaTagIds: $metaTagIds, extra: $extra)';
}


}

/// @nodoc
abstract mixin class _$LectureCopyWith<$Res> implements $LectureCopyWith<$Res> {
  factory _$LectureCopyWith(_Lecture value, $Res Function(_Lecture) _then) = __$LectureCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? subtitle, String? description, double durationSeconds, List<MediaRepresentation> representations, List<Resource> resources, String? parentId, int displayOrder, List<String> metaTagIds, bool extra
});




}
/// @nodoc
class __$LectureCopyWithImpl<$Res>
    implements _$LectureCopyWith<$Res> {
  __$LectureCopyWithImpl(this._self, this._then);

  final _Lecture _self;
  final $Res Function(_Lecture) _then;

/// Create a copy of Lecture
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? subtitle = freezed,Object? description = freezed,Object? durationSeconds = null,Object? representations = null,Object? resources = null,Object? parentId = freezed,Object? displayOrder = null,Object? metaTagIds = null,Object? extra = null,}) {
  return _then(_Lecture(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as double,representations: null == representations ? _self._representations : representations // ignore: cast_nullable_to_non_nullable
as List<MediaRepresentation>,resources: null == resources ? _self._resources : resources // ignore: cast_nullable_to_non_nullable
as List<Resource>,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,displayOrder: null == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int,metaTagIds: null == metaTagIds ? _self._metaTagIds : metaTagIds // ignore: cast_nullable_to_non_nullable
as List<String>,extra: null == extra ? _self.extra : extra // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
