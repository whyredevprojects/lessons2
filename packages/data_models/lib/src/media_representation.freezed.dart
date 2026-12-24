// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'media_representation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MediaRepresentation {

 String get id; String get url; String get type; String? get codec; String? get qualityLabel; int? get fileSizeBytes;/// Which version of the recording this is, when a lecture has more than
/// one (its sound cleaned up, say), by an id the app chooses. Null for
/// the original. Every version runs to the same clock, so a time in one
/// is the same moment in the others.
 String? get version;
/// Create a copy of MediaRepresentation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaRepresentationCopyWith<MediaRepresentation> get copyWith => _$MediaRepresentationCopyWithImpl<MediaRepresentation>(this as MediaRepresentation, _$identity);

  /// Serializes this MediaRepresentation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MediaRepresentation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaRepresentation&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.codec, _this.codec) || other.codec == _this.codec)&&(identical(other.qualityLabel, _this.qualityLabel) || other.qualityLabel == _this.qualityLabel)&&(identical(other.fileSizeBytes, _this.fileSizeBytes) || other.fileSizeBytes == _this.fileSizeBytes)&&(identical(other.version, _this.version) || other.version == _this.version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MediaRepresentation;
  return Object.hash(runtimeType,_this.id,_this.url,_this.type,_this.codec,_this.qualityLabel,_this.fileSizeBytes,_this.version);
}

@override
String toString() {
  final _this = this as MediaRepresentation;
  return 'MediaRepresentation(id: ${_this.id}, url: ${_this.url}, type: ${_this.type}, codec: ${_this.codec}, qualityLabel: ${_this.qualityLabel}, fileSizeBytes: ${_this.fileSizeBytes}, version: ${_this.version})';
}


}

/// @nodoc
abstract mixin class $MediaRepresentationCopyWith<$Res>  {
  factory $MediaRepresentationCopyWith(MediaRepresentation value, $Res Function(MediaRepresentation) _then) = _$MediaRepresentationCopyWithImpl;
@useResult
$Res call({
 String id, String url, String type, String? codec, String? qualityLabel, int? fileSizeBytes, String? version
});




}
/// @nodoc
class _$MediaRepresentationCopyWithImpl<$Res>
    implements $MediaRepresentationCopyWith<$Res> {
  _$MediaRepresentationCopyWithImpl(this._self, this._then);

  final MediaRepresentation _self;
  final $Res Function(MediaRepresentation) _then;

/// Create a copy of MediaRepresentation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? url = null,Object? type = null,Object? codec = freezed,Object? qualityLabel = freezed,Object? fileSizeBytes = freezed,Object? version = freezed,}) {
  return _then(MediaRepresentation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,codec: freezed == codec ? _self.codec : codec // ignore: cast_nullable_to_non_nullable
as String?,qualityLabel: freezed == qualityLabel ? _self.qualityLabel : qualityLabel // ignore: cast_nullable_to_non_nullable
as String?,fileSizeBytes: freezed == fileSizeBytes ? _self.fileSizeBytes : fileSizeBytes // ignore: cast_nullable_to_non_nullable
as int?,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MediaRepresentation].
extension MediaRepresentationPatterns on MediaRepresentation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MediaRepresentation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MediaRepresentation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MediaRepresentation value)  $default,){
final _that = this;
switch (_that) {
case _MediaRepresentation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MediaRepresentation value)?  $default,){
final _that = this;
switch (_that) {
case _MediaRepresentation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String url,  String type,  String? codec,  String? qualityLabel,  int? fileSizeBytes,  String? version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MediaRepresentation() when $default != null:
return $default(_that.id,_that.url,_that.type,_that.codec,_that.qualityLabel,_that.fileSizeBytes,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String url,  String type,  String? codec,  String? qualityLabel,  int? fileSizeBytes,  String? version)  $default,) {final _that = this;
switch (_that) {
case _MediaRepresentation():
return $default(_that.id,_that.url,_that.type,_that.codec,_that.qualityLabel,_that.fileSizeBytes,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String url,  String type,  String? codec,  String? qualityLabel,  int? fileSizeBytes,  String? version)?  $default,) {final _that = this;
switch (_that) {
case _MediaRepresentation() when $default != null:
return $default(_that.id,_that.url,_that.type,_that.codec,_that.qualityLabel,_that.fileSizeBytes,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MediaRepresentation implements MediaRepresentation {
  const _MediaRepresentation({required this.id, required this.url, required this.type, this.codec, this.qualityLabel, this.fileSizeBytes, this.version});
  factory _MediaRepresentation.fromJson(Map<String, dynamic> json) => _$MediaRepresentationFromJson(json);

@override final  String id;
@override final  String url;
@override final  String type;
@override final  String? codec;
@override final  String? qualityLabel;
@override final  int? fileSizeBytes;
/// Which version of the recording this is, when a lecture has more than
/// one (its sound cleaned up, say), by an id the app chooses. Null for
/// the original. Every version runs to the same clock, so a time in one
/// is the same moment in the others.
@override final  String? version;

/// Create a copy of MediaRepresentation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaRepresentationCopyWith<_MediaRepresentation> get copyWith => __$MediaRepresentationCopyWithImpl<_MediaRepresentation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MediaRepresentationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaRepresentation&&(identical(other.id, id) || other.id == id)&&(identical(other.url, url) || other.url == url)&&(identical(other.type, type) || other.type == type)&&(identical(other.codec, codec) || other.codec == codec)&&(identical(other.qualityLabel, qualityLabel) || other.qualityLabel == qualityLabel)&&(identical(other.fileSizeBytes, fileSizeBytes) || other.fileSizeBytes == fileSizeBytes)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,url,type,codec,qualityLabel,fileSizeBytes,version);
}

@override
String toString() {
    return 'MediaRepresentation(id: $id, url: $url, type: $type, codec: $codec, qualityLabel: $qualityLabel, fileSizeBytes: $fileSizeBytes, version: $version)';
}


}

/// @nodoc
abstract mixin class _$MediaRepresentationCopyWith<$Res> implements $MediaRepresentationCopyWith<$Res> {
  factory _$MediaRepresentationCopyWith(_MediaRepresentation value, $Res Function(_MediaRepresentation) _then) = __$MediaRepresentationCopyWithImpl;
@override @useResult
$Res call({
 String id, String url, String type, String? codec, String? qualityLabel, int? fileSizeBytes, String? version
});




}
/// @nodoc
class __$MediaRepresentationCopyWithImpl<$Res>
    implements _$MediaRepresentationCopyWith<$Res> {
  __$MediaRepresentationCopyWithImpl(this._self, this._then);

  final _MediaRepresentation _self;
  final $Res Function(_MediaRepresentation) _then;

/// Create a copy of MediaRepresentation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? url = null,Object? type = null,Object? codec = freezed,Object? qualityLabel = freezed,Object? fileSizeBytes = freezed,Object? version = freezed,}) {
  return _then(_MediaRepresentation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,codec: freezed == codec ? _self.codec : codec // ignore: cast_nullable_to_non_nullable
as String?,qualityLabel: freezed == qualityLabel ? _self.qualityLabel : qualityLabel // ignore: cast_nullable_to_non_nullable
as String?,fileSizeBytes: freezed == fileSizeBytes ? _self.fileSizeBytes : fileSizeBytes // ignore: cast_nullable_to_non_nullable
as int?,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
