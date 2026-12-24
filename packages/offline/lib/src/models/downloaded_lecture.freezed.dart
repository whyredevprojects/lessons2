// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'downloaded_lecture.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DownloadedLecture {

 String get lectureId; String get title;/// The file in app storage; empty for a download saved to a folder the
/// user picked (see [fileUri]) and while in progress.
 String get filePath; DateTime get downloadedAt; String? get taskId; double? get progress;/// The file in a folder the user picked (`content://` on Android, a
/// `file://` URL on iOS). Set instead of [filePath] once finished.
 String? get fileUri;/// The picked folder the download was saved into, as stored when picked.
/// On iOS access to [fileUri] is regained through it.
 String? get folderUri;/// Downloaded automatically (ahead of listening) rather than by the
/// user. Automatic downloads are hidden from the UI, kept up to a limit
/// and removed oldest first; a user's Download turns one into theirs.
 bool get isAuto;/// When an automatic download was last wanted (listened to, or due up
/// next); falls back to [downloadedAt]. Picks which go first.
 DateTime? get lastUsedAt;/// The `MediaRepresentation.version` of the file; null for the
/// original. It plays as saved, whatever is preferred later.
 String? get audioVersion;
/// Create a copy of DownloadedLecture
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DownloadedLectureCopyWith<DownloadedLecture> get copyWith => _$DownloadedLectureCopyWithImpl<DownloadedLecture>(this as DownloadedLecture, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DownloadedLecture;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DownloadedLecture&&(identical(other.lectureId, _this.lectureId) || other.lectureId == _this.lectureId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.filePath, _this.filePath) || other.filePath == _this.filePath)&&(identical(other.downloadedAt, _this.downloadedAt) || other.downloadedAt == _this.downloadedAt)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.progress, _this.progress) || other.progress == _this.progress)&&(identical(other.fileUri, _this.fileUri) || other.fileUri == _this.fileUri)&&(identical(other.folderUri, _this.folderUri) || other.folderUri == _this.folderUri)&&(identical(other.isAuto, _this.isAuto) || other.isAuto == _this.isAuto)&&(identical(other.lastUsedAt, _this.lastUsedAt) || other.lastUsedAt == _this.lastUsedAt)&&(identical(other.audioVersion, _this.audioVersion) || other.audioVersion == _this.audioVersion));
}


@override
int get hashCode {
  final _this = this as DownloadedLecture;
  return Object.hash(runtimeType,_this.lectureId,_this.title,_this.filePath,_this.downloadedAt,_this.taskId,_this.progress,_this.fileUri,_this.folderUri,_this.isAuto,_this.lastUsedAt,_this.audioVersion);
}

@override
String toString() {
  final _this = this as DownloadedLecture;
  return 'DownloadedLecture(lectureId: ${_this.lectureId}, title: ${_this.title}, filePath: ${_this.filePath}, downloadedAt: ${_this.downloadedAt}, taskId: ${_this.taskId}, progress: ${_this.progress}, fileUri: ${_this.fileUri}, folderUri: ${_this.folderUri}, isAuto: ${_this.isAuto}, lastUsedAt: ${_this.lastUsedAt}, audioVersion: ${_this.audioVersion})';
}


}

/// @nodoc
abstract mixin class $DownloadedLectureCopyWith<$Res>  {
  factory $DownloadedLectureCopyWith(DownloadedLecture value, $Res Function(DownloadedLecture) _then) = _$DownloadedLectureCopyWithImpl;
@useResult
$Res call({
 String lectureId, String title, String filePath, DateTime downloadedAt, String? taskId, double? progress, String? fileUri, String? folderUri, bool isAuto, DateTime? lastUsedAt, String? audioVersion
});




}
/// @nodoc
class _$DownloadedLectureCopyWithImpl<$Res>
    implements $DownloadedLectureCopyWith<$Res> {
  _$DownloadedLectureCopyWithImpl(this._self, this._then);

  final DownloadedLecture _self;
  final $Res Function(DownloadedLecture) _then;

/// Create a copy of DownloadedLecture
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lectureId = null,Object? title = null,Object? filePath = null,Object? downloadedAt = null,Object? taskId = freezed,Object? progress = freezed,Object? fileUri = freezed,Object? folderUri = freezed,Object? isAuto = null,Object? lastUsedAt = freezed,Object? audioVersion = freezed,}) {
  return _then(DownloadedLecture(
lectureId: null == lectureId ? _self.lectureId : lectureId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,filePath: null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,downloadedAt: null == downloadedAt ? _self.downloadedAt : downloadedAt // ignore: cast_nullable_to_non_nullable
as DateTime,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String?,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double?,fileUri: freezed == fileUri ? _self.fileUri : fileUri // ignore: cast_nullable_to_non_nullable
as String?,folderUri: freezed == folderUri ? _self.folderUri : folderUri // ignore: cast_nullable_to_non_nullable
as String?,isAuto: null == isAuto ? _self.isAuto : isAuto // ignore: cast_nullable_to_non_nullable
as bool,lastUsedAt: freezed == lastUsedAt ? _self.lastUsedAt : lastUsedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,audioVersion: freezed == audioVersion ? _self.audioVersion : audioVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DownloadedLecture].
extension DownloadedLecturePatterns on DownloadedLecture {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DownloadedLecture value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DownloadedLecture() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DownloadedLecture value)  $default,){
final _that = this;
switch (_that) {
case _DownloadedLecture():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DownloadedLecture value)?  $default,){
final _that = this;
switch (_that) {
case _DownloadedLecture() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String lectureId,  String title,  String filePath,  DateTime downloadedAt,  String? taskId,  double? progress,  String? fileUri,  String? folderUri,  bool isAuto,  DateTime? lastUsedAt,  String? audioVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DownloadedLecture() when $default != null:
return $default(_that.lectureId,_that.title,_that.filePath,_that.downloadedAt,_that.taskId,_that.progress,_that.fileUri,_that.folderUri,_that.isAuto,_that.lastUsedAt,_that.audioVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String lectureId,  String title,  String filePath,  DateTime downloadedAt,  String? taskId,  double? progress,  String? fileUri,  String? folderUri,  bool isAuto,  DateTime? lastUsedAt,  String? audioVersion)  $default,) {final _that = this;
switch (_that) {
case _DownloadedLecture():
return $default(_that.lectureId,_that.title,_that.filePath,_that.downloadedAt,_that.taskId,_that.progress,_that.fileUri,_that.folderUri,_that.isAuto,_that.lastUsedAt,_that.audioVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String lectureId,  String title,  String filePath,  DateTime downloadedAt,  String? taskId,  double? progress,  String? fileUri,  String? folderUri,  bool isAuto,  DateTime? lastUsedAt,  String? audioVersion)?  $default,) {final _that = this;
switch (_that) {
case _DownloadedLecture() when $default != null:
return $default(_that.lectureId,_that.title,_that.filePath,_that.downloadedAt,_that.taskId,_that.progress,_that.fileUri,_that.folderUri,_that.isAuto,_that.lastUsedAt,_that.audioVersion);case _:
  return null;

}
}

}

/// @nodoc


class _DownloadedLecture implements DownloadedLecture {
  const _DownloadedLecture({required this.lectureId, required this.title, required this.filePath, required this.downloadedAt, this.taskId, this.progress, this.fileUri, this.folderUri, this.isAuto = false, this.lastUsedAt, this.audioVersion});
  

@override final  String lectureId;
@override final  String title;
/// The file in app storage; empty for a download saved to a folder the
/// user picked (see [fileUri]) and while in progress.
@override final  String filePath;
@override final  DateTime downloadedAt;
@override final  String? taskId;
@override final  double? progress;
/// The file in a folder the user picked (`content://` on Android, a
/// `file://` URL on iOS). Set instead of [filePath] once finished.
@override final  String? fileUri;
/// The picked folder the download was saved into, as stored when picked.
/// On iOS access to [fileUri] is regained through it.
@override final  String? folderUri;
/// Downloaded automatically (ahead of listening) rather than by the
/// user. Automatic downloads are hidden from the UI, kept up to a limit
/// and removed oldest first; a user's Download turns one into theirs.
@override@JsonKey() final  bool isAuto;
/// When an automatic download was last wanted (listened to, or due up
/// next); falls back to [downloadedAt]. Picks which go first.
@override final  DateTime? lastUsedAt;
/// The `MediaRepresentation.version` of the file; null for the
/// original. It plays as saved, whatever is preferred later.
@override final  String? audioVersion;

/// Create a copy of DownloadedLecture
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DownloadedLectureCopyWith<_DownloadedLecture> get copyWith => __$DownloadedLectureCopyWithImpl<_DownloadedLecture>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DownloadedLecture&&(identical(other.lectureId, lectureId) || other.lectureId == lectureId)&&(identical(other.title, title) || other.title == title)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.downloadedAt, downloadedAt) || other.downloadedAt == downloadedAt)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.fileUri, fileUri) || other.fileUri == fileUri)&&(identical(other.folderUri, folderUri) || other.folderUri == folderUri)&&(identical(other.isAuto, isAuto) || other.isAuto == isAuto)&&(identical(other.lastUsedAt, lastUsedAt) || other.lastUsedAt == lastUsedAt)&&(identical(other.audioVersion, audioVersion) || other.audioVersion == audioVersion));
}


@override
int get hashCode {
    return Object.hash(runtimeType,lectureId,title,filePath,downloadedAt,taskId,progress,fileUri,folderUri,isAuto,lastUsedAt,audioVersion);
}

@override
String toString() {
    return 'DownloadedLecture(lectureId: $lectureId, title: $title, filePath: $filePath, downloadedAt: $downloadedAt, taskId: $taskId, progress: $progress, fileUri: $fileUri, folderUri: $folderUri, isAuto: $isAuto, lastUsedAt: $lastUsedAt, audioVersion: $audioVersion)';
}


}

/// @nodoc
abstract mixin class _$DownloadedLectureCopyWith<$Res> implements $DownloadedLectureCopyWith<$Res> {
  factory _$DownloadedLectureCopyWith(_DownloadedLecture value, $Res Function(_DownloadedLecture) _then) = __$DownloadedLectureCopyWithImpl;
@override @useResult
$Res call({
 String lectureId, String title, String filePath, DateTime downloadedAt, String? taskId, double? progress, String? fileUri, String? folderUri, bool isAuto, DateTime? lastUsedAt, String? audioVersion
});




}
/// @nodoc
class __$DownloadedLectureCopyWithImpl<$Res>
    implements _$DownloadedLectureCopyWith<$Res> {
  __$DownloadedLectureCopyWithImpl(this._self, this._then);

  final _DownloadedLecture _self;
  final $Res Function(_DownloadedLecture) _then;

/// Create a copy of DownloadedLecture
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lectureId = null,Object? title = null,Object? filePath = null,Object? downloadedAt = null,Object? taskId = freezed,Object? progress = freezed,Object? fileUri = freezed,Object? folderUri = freezed,Object? isAuto = null,Object? lastUsedAt = freezed,Object? audioVersion = freezed,}) {
  return _then(_DownloadedLecture(
lectureId: null == lectureId ? _self.lectureId : lectureId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,filePath: null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,downloadedAt: null == downloadedAt ? _self.downloadedAt : downloadedAt // ignore: cast_nullable_to_non_nullable
as DateTime,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String?,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double?,fileUri: freezed == fileUri ? _self.fileUri : fileUri // ignore: cast_nullable_to_non_nullable
as String?,folderUri: freezed == folderUri ? _self.folderUri : folderUri // ignore: cast_nullable_to_non_nullable
as String?,isAuto: null == isAuto ? _self.isAuto : isAuto // ignore: cast_nullable_to_non_nullable
as bool,lastUsedAt: freezed == lastUsedAt ? _self.lastUsedAt : lastUsedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,audioVersion: freezed == audioVersion ? _self.audioVersion : audioVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
