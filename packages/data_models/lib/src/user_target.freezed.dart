// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_target.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
UserTarget _$UserTargetFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'lecture':
          return LectureUserTarget.fromJson(
            json
          );
                case 'series':
          return SeriesUserTarget.fromJson(
            json
          );
                case 'navigationTag':
          return NavigationTagUserTarget.fromJson(
            json
          );
                case 'metaTag':
          return MetaTagUserTarget.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'runtimeType',
  'UserTarget',
  'Invalid union type "${json['runtimeType']}"!'
);
        }
      
}

/// @nodoc
mixin _$UserTarget {

 String get id;
/// Create a copy of UserTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserTargetCopyWith<UserTarget> get copyWith => _$UserTargetCopyWithImpl<UserTarget>(this as UserTarget, _$identity);

  /// Serializes this UserTarget to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserTarget&&(identical(other.id, _this.id) || other.id == _this.id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserTarget;
  return Object.hash(runtimeType,_this.id);
}

@override
String toString() {
  final _this = this as UserTarget;
  return 'UserTarget(id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $UserTargetCopyWith<$Res>  {
  factory $UserTargetCopyWith(UserTarget value, $Res Function(UserTarget) _then) = _$UserTargetCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$UserTargetCopyWithImpl<$Res>
    implements $UserTargetCopyWith<$Res> {
  _$UserTargetCopyWithImpl(this._self, this._then);

  final UserTarget _self;
  final $Res Function(UserTarget) _then;

/// Create a copy of UserTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [UserTarget].
extension UserTargetPatterns on UserTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LectureUserTarget value)?  lecture,TResult Function( SeriesUserTarget value)?  series,TResult Function( NavigationTagUserTarget value)?  navigationTag,TResult Function( MetaTagUserTarget value)?  metaTag,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LectureUserTarget() when lecture != null:
return lecture(_that);case SeriesUserTarget() when series != null:
return series(_that);case NavigationTagUserTarget() when navigationTag != null:
return navigationTag(_that);case MetaTagUserTarget() when metaTag != null:
return metaTag(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LectureUserTarget value)  lecture,required TResult Function( SeriesUserTarget value)  series,required TResult Function( NavigationTagUserTarget value)  navigationTag,required TResult Function( MetaTagUserTarget value)  metaTag,}){
final _that = this;
switch (_that) {
case LectureUserTarget():
return lecture(_that);case SeriesUserTarget():
return series(_that);case NavigationTagUserTarget():
return navigationTag(_that);case MetaTagUserTarget():
return metaTag(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LectureUserTarget value)?  lecture,TResult? Function( SeriesUserTarget value)?  series,TResult? Function( NavigationTagUserTarget value)?  navigationTag,TResult? Function( MetaTagUserTarget value)?  metaTag,}){
final _that = this;
switch (_that) {
case LectureUserTarget() when lecture != null:
return lecture(_that);case SeriesUserTarget() when series != null:
return series(_that);case NavigationTagUserTarget() when navigationTag != null:
return navigationTag(_that);case MetaTagUserTarget() when metaTag != null:
return metaTag(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id)?  lecture,TResult Function( String id)?  series,TResult Function( String id)?  navigationTag,TResult Function( String id)?  metaTag,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LectureUserTarget() when lecture != null:
return lecture(_that.id);case SeriesUserTarget() when series != null:
return series(_that.id);case NavigationTagUserTarget() when navigationTag != null:
return navigationTag(_that.id);case MetaTagUserTarget() when metaTag != null:
return metaTag(_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id)  lecture,required TResult Function( String id)  series,required TResult Function( String id)  navigationTag,required TResult Function( String id)  metaTag,}) {final _that = this;
switch (_that) {
case LectureUserTarget():
return lecture(_that.id);case SeriesUserTarget():
return series(_that.id);case NavigationTagUserTarget():
return navigationTag(_that.id);case MetaTagUserTarget():
return metaTag(_that.id);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id)?  lecture,TResult? Function( String id)?  series,TResult? Function( String id)?  navigationTag,TResult? Function( String id)?  metaTag,}) {final _that = this;
switch (_that) {
case LectureUserTarget() when lecture != null:
return lecture(_that.id);case SeriesUserTarget() when series != null:
return series(_that.id);case NavigationTagUserTarget() when navigationTag != null:
return navigationTag(_that.id);case MetaTagUserTarget() when metaTag != null:
return metaTag(_that.id);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class LectureUserTarget extends UserTarget {
  const LectureUserTarget(this.id, { String? $type}): $type = $type ?? 'lecture',super._();
  factory LectureUserTarget.fromJson(Map<String, dynamic> json) => _$LectureUserTargetFromJson(json);

@override final  String id;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of UserTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LectureUserTargetCopyWith<LectureUserTarget> get copyWith => _$LectureUserTargetCopyWithImpl<LectureUserTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LectureUserTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LectureUserTarget&&(identical(other.id, id) || other.id == id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'UserTarget.lecture(id: $id)';
}


}

/// @nodoc
abstract mixin class $LectureUserTargetCopyWith<$Res> implements $UserTargetCopyWith<$Res> {
  factory $LectureUserTargetCopyWith(LectureUserTarget value, $Res Function(LectureUserTarget) _then) = _$LectureUserTargetCopyWithImpl;
@override @useResult
$Res call({
 String id
});




}
/// @nodoc
class _$LectureUserTargetCopyWithImpl<$Res>
    implements $LectureUserTargetCopyWith<$Res> {
  _$LectureUserTargetCopyWithImpl(this._self, this._then);

  final LectureUserTarget _self;
  final $Res Function(LectureUserTarget) _then;

/// Create a copy of UserTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(LectureUserTarget(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable()

class SeriesUserTarget extends UserTarget {
  const SeriesUserTarget(this.id, { String? $type}): $type = $type ?? 'series',super._();
  factory SeriesUserTarget.fromJson(Map<String, dynamic> json) => _$SeriesUserTargetFromJson(json);

@override final  String id;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of UserTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeriesUserTargetCopyWith<SeriesUserTarget> get copyWith => _$SeriesUserTargetCopyWithImpl<SeriesUserTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeriesUserTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SeriesUserTarget&&(identical(other.id, id) || other.id == id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'UserTarget.series(id: $id)';
}


}

/// @nodoc
abstract mixin class $SeriesUserTargetCopyWith<$Res> implements $UserTargetCopyWith<$Res> {
  factory $SeriesUserTargetCopyWith(SeriesUserTarget value, $Res Function(SeriesUserTarget) _then) = _$SeriesUserTargetCopyWithImpl;
@override @useResult
$Res call({
 String id
});




}
/// @nodoc
class _$SeriesUserTargetCopyWithImpl<$Res>
    implements $SeriesUserTargetCopyWith<$Res> {
  _$SeriesUserTargetCopyWithImpl(this._self, this._then);

  final SeriesUserTarget _self;
  final $Res Function(SeriesUserTarget) _then;

/// Create a copy of UserTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(SeriesUserTarget(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable()

class NavigationTagUserTarget extends UserTarget {
  const NavigationTagUserTarget(this.id, { String? $type}): $type = $type ?? 'navigationTag',super._();
  factory NavigationTagUserTarget.fromJson(Map<String, dynamic> json) => _$NavigationTagUserTargetFromJson(json);

@override final  String id;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of UserTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NavigationTagUserTargetCopyWith<NavigationTagUserTarget> get copyWith => _$NavigationTagUserTargetCopyWithImpl<NavigationTagUserTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NavigationTagUserTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationTagUserTarget&&(identical(other.id, id) || other.id == id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'UserTarget.navigationTag(id: $id)';
}


}

/// @nodoc
abstract mixin class $NavigationTagUserTargetCopyWith<$Res> implements $UserTargetCopyWith<$Res> {
  factory $NavigationTagUserTargetCopyWith(NavigationTagUserTarget value, $Res Function(NavigationTagUserTarget) _then) = _$NavigationTagUserTargetCopyWithImpl;
@override @useResult
$Res call({
 String id
});




}
/// @nodoc
class _$NavigationTagUserTargetCopyWithImpl<$Res>
    implements $NavigationTagUserTargetCopyWith<$Res> {
  _$NavigationTagUserTargetCopyWithImpl(this._self, this._then);

  final NavigationTagUserTarget _self;
  final $Res Function(NavigationTagUserTarget) _then;

/// Create a copy of UserTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(NavigationTagUserTarget(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable()

class MetaTagUserTarget extends UserTarget {
  const MetaTagUserTarget(this.id, { String? $type}): $type = $type ?? 'metaTag',super._();
  factory MetaTagUserTarget.fromJson(Map<String, dynamic> json) => _$MetaTagUserTargetFromJson(json);

@override final  String id;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of UserTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MetaTagUserTargetCopyWith<MetaTagUserTarget> get copyWith => _$MetaTagUserTargetCopyWithImpl<MetaTagUserTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MetaTagUserTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MetaTagUserTarget&&(identical(other.id, id) || other.id == id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'UserTarget.metaTag(id: $id)';
}


}

/// @nodoc
abstract mixin class $MetaTagUserTargetCopyWith<$Res> implements $UserTargetCopyWith<$Res> {
  factory $MetaTagUserTargetCopyWith(MetaTagUserTarget value, $Res Function(MetaTagUserTarget) _then) = _$MetaTagUserTargetCopyWithImpl;
@override @useResult
$Res call({
 String id
});




}
/// @nodoc
class _$MetaTagUserTargetCopyWithImpl<$Res>
    implements $MetaTagUserTargetCopyWith<$Res> {
  _$MetaTagUserTargetCopyWithImpl(this._self, this._then);

  final MetaTagUserTarget _self;
  final $Res Function(MetaTagUserTarget) _then;

/// Create a copy of UserTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(MetaTagUserTarget(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
