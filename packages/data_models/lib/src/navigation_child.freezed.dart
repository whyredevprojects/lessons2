// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'navigation_child.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
NavigationChild _$NavigationChildFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'subTag':
          return SubTagChild.fromJson(
            json
          );
                case 'lecture':
          return LectureChild.fromJson(
            json
          );
                case 'series':
          return SeriesChild.fromJson(
            json
          );
                case 'metaTag':
          return MetaTagChild.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'runtimeType',
  'NavigationChild',
  'Invalid union type "${json['runtimeType']}"!'
);
        }
      
}

/// @nodoc
mixin _$NavigationChild {



  /// Serializes this NavigationChild to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationChild);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NavigationChild()';
}


}

/// @nodoc
class $NavigationChildCopyWith<$Res>  {
$NavigationChildCopyWith(NavigationChild _, $Res Function(NavigationChild) __);
}


/// Adds pattern-matching-related methods to [NavigationChild].
extension NavigationChildPatterns on NavigationChild {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SubTagChild value)?  subTag,TResult Function( LectureChild value)?  lecture,TResult Function( SeriesChild value)?  series,TResult Function( MetaTagChild value)?  metaTag,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SubTagChild() when subTag != null:
return subTag(_that);case LectureChild() when lecture != null:
return lecture(_that);case SeriesChild() when series != null:
return series(_that);case MetaTagChild() when metaTag != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SubTagChild value)  subTag,required TResult Function( LectureChild value)  lecture,required TResult Function( SeriesChild value)  series,required TResult Function( MetaTagChild value)  metaTag,}){
final _that = this;
switch (_that) {
case SubTagChild():
return subTag(_that);case LectureChild():
return lecture(_that);case SeriesChild():
return series(_that);case MetaTagChild():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SubTagChild value)?  subTag,TResult? Function( LectureChild value)?  lecture,TResult? Function( SeriesChild value)?  series,TResult? Function( MetaTagChild value)?  metaTag,}){
final _that = this;
switch (_that) {
case SubTagChild() when subTag != null:
return subTag(_that);case LectureChild() when lecture != null:
return lecture(_that);case SeriesChild() when series != null:
return series(_that);case MetaTagChild() when metaTag != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( NavigationTag tag)?  subTag,TResult Function( Lecture lecture)?  lecture,TResult Function( Series series)?  series,TResult Function( MetaTag tag)?  metaTag,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SubTagChild() when subTag != null:
return subTag(_that.tag);case LectureChild() when lecture != null:
return lecture(_that.lecture);case SeriesChild() when series != null:
return series(_that.series);case MetaTagChild() when metaTag != null:
return metaTag(_that.tag);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( NavigationTag tag)  subTag,required TResult Function( Lecture lecture)  lecture,required TResult Function( Series series)  series,required TResult Function( MetaTag tag)  metaTag,}) {final _that = this;
switch (_that) {
case SubTagChild():
return subTag(_that.tag);case LectureChild():
return lecture(_that.lecture);case SeriesChild():
return series(_that.series);case MetaTagChild():
return metaTag(_that.tag);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( NavigationTag tag)?  subTag,TResult? Function( Lecture lecture)?  lecture,TResult? Function( Series series)?  series,TResult? Function( MetaTag tag)?  metaTag,}) {final _that = this;
switch (_that) {
case SubTagChild() when subTag != null:
return subTag(_that.tag);case LectureChild() when lecture != null:
return lecture(_that.lecture);case SeriesChild() when series != null:
return series(_that.series);case MetaTagChild() when metaTag != null:
return metaTag(_that.tag);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class SubTagChild extends NavigationChild {
  const SubTagChild(this.tag, { String? $type}): $type = $type ?? 'subTag',super._();
  factory SubTagChild.fromJson(Map<String, dynamic> json) => _$SubTagChildFromJson(json);

 final  NavigationTag tag;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of NavigationChild
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubTagChildCopyWith<SubTagChild> get copyWith => _$SubTagChildCopyWithImpl<SubTagChild>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubTagChildToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SubTagChild&&(identical(other.tag, tag) || other.tag == tag));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tag);
}

@override
String toString() {
    return 'NavigationChild.subTag(tag: $tag)';
}


}

/// @nodoc
abstract mixin class $SubTagChildCopyWith<$Res> implements $NavigationChildCopyWith<$Res> {
  factory $SubTagChildCopyWith(SubTagChild value, $Res Function(SubTagChild) _then) = _$SubTagChildCopyWithImpl;
@useResult
$Res call({
 NavigationTag tag
});


$NavigationTagCopyWith<$Res> get tag;

}
/// @nodoc
class _$SubTagChildCopyWithImpl<$Res>
    implements $SubTagChildCopyWith<$Res> {
  _$SubTagChildCopyWithImpl(this._self, this._then);

  final SubTagChild _self;
  final $Res Function(SubTagChild) _then;

/// Create a copy of NavigationChild
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? tag = null,}) {
  return _then(SubTagChild(
null == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as NavigationTag,
  ));
}

/// Create a copy of NavigationChild
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NavigationTagCopyWith<$Res> get tag {
  
  return $NavigationTagCopyWith<$Res>(_self.tag, (value) {
    return _then(_self.copyWith(tag: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class LectureChild extends NavigationChild {
  const LectureChild(this.lecture, { String? $type}): $type = $type ?? 'lecture',super._();
  factory LectureChild.fromJson(Map<String, dynamic> json) => _$LectureChildFromJson(json);

 final  Lecture lecture;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of NavigationChild
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LectureChildCopyWith<LectureChild> get copyWith => _$LectureChildCopyWithImpl<LectureChild>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LectureChildToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LectureChild&&(identical(other.lecture, lecture) || other.lecture == lecture));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lecture);
}

@override
String toString() {
    return 'NavigationChild.lecture(lecture: $lecture)';
}


}

/// @nodoc
abstract mixin class $LectureChildCopyWith<$Res> implements $NavigationChildCopyWith<$Res> {
  factory $LectureChildCopyWith(LectureChild value, $Res Function(LectureChild) _then) = _$LectureChildCopyWithImpl;
@useResult
$Res call({
 Lecture lecture
});


$LectureCopyWith<$Res> get lecture;

}
/// @nodoc
class _$LectureChildCopyWithImpl<$Res>
    implements $LectureChildCopyWith<$Res> {
  _$LectureChildCopyWithImpl(this._self, this._then);

  final LectureChild _self;
  final $Res Function(LectureChild) _then;

/// Create a copy of NavigationChild
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? lecture = null,}) {
  return _then(LectureChild(
null == lecture ? _self.lecture : lecture // ignore: cast_nullable_to_non_nullable
as Lecture,
  ));
}

/// Create a copy of NavigationChild
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LectureCopyWith<$Res> get lecture {
  
  return $LectureCopyWith<$Res>(_self.lecture, (value) {
    return _then(_self.copyWith(lecture: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class SeriesChild extends NavigationChild {
  const SeriesChild(this.series, { String? $type}): $type = $type ?? 'series',super._();
  factory SeriesChild.fromJson(Map<String, dynamic> json) => _$SeriesChildFromJson(json);

 final  Series series;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of NavigationChild
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeriesChildCopyWith<SeriesChild> get copyWith => _$SeriesChildCopyWithImpl<SeriesChild>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeriesChildToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SeriesChild&&(identical(other.series, series) || other.series == series));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,series);
}

@override
String toString() {
    return 'NavigationChild.series(series: $series)';
}


}

/// @nodoc
abstract mixin class $SeriesChildCopyWith<$Res> implements $NavigationChildCopyWith<$Res> {
  factory $SeriesChildCopyWith(SeriesChild value, $Res Function(SeriesChild) _then) = _$SeriesChildCopyWithImpl;
@useResult
$Res call({
 Series series
});


$SeriesCopyWith<$Res> get series;

}
/// @nodoc
class _$SeriesChildCopyWithImpl<$Res>
    implements $SeriesChildCopyWith<$Res> {
  _$SeriesChildCopyWithImpl(this._self, this._then);

  final SeriesChild _self;
  final $Res Function(SeriesChild) _then;

/// Create a copy of NavigationChild
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? series = null,}) {
  return _then(SeriesChild(
null == series ? _self.series : series // ignore: cast_nullable_to_non_nullable
as Series,
  ));
}

/// Create a copy of NavigationChild
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SeriesCopyWith<$Res> get series {
  
  return $SeriesCopyWith<$Res>(_self.series, (value) {
    return _then(_self.copyWith(series: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class MetaTagChild extends NavigationChild {
  const MetaTagChild(this.tag, { String? $type}): $type = $type ?? 'metaTag',super._();
  factory MetaTagChild.fromJson(Map<String, dynamic> json) => _$MetaTagChildFromJson(json);

 final  MetaTag tag;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of NavigationChild
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MetaTagChildCopyWith<MetaTagChild> get copyWith => _$MetaTagChildCopyWithImpl<MetaTagChild>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MetaTagChildToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MetaTagChild&&(identical(other.tag, tag) || other.tag == tag));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tag);
}

@override
String toString() {
    return 'NavigationChild.metaTag(tag: $tag)';
}


}

/// @nodoc
abstract mixin class $MetaTagChildCopyWith<$Res> implements $NavigationChildCopyWith<$Res> {
  factory $MetaTagChildCopyWith(MetaTagChild value, $Res Function(MetaTagChild) _then) = _$MetaTagChildCopyWithImpl;
@useResult
$Res call({
 MetaTag tag
});


$MetaTagCopyWith<$Res> get tag;

}
/// @nodoc
class _$MetaTagChildCopyWithImpl<$Res>
    implements $MetaTagChildCopyWith<$Res> {
  _$MetaTagChildCopyWithImpl(this._self, this._then);

  final MetaTagChild _self;
  final $Res Function(MetaTagChild) _then;

/// Create a copy of NavigationChild
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? tag = null,}) {
  return _then(MetaTagChild(
null == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as MetaTag,
  ));
}

/// Create a copy of NavigationChild
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetaTagCopyWith<$Res> get tag {
  
  return $MetaTagCopyWith<$Res>(_self.tag, (value) {
    return _then(_self.copyWith(tag: value));
  });
}
}

// dart format on
