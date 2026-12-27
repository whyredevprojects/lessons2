// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppSettings {

 String get startDestination; bool get autoplayNext;/// Download a class after a short listen, and the classes after it.
 bool get autoDownload;/// How many classes after the current one to download automatically
/// (0–5). Capped silently to one less than [autoDownloadMaxKept].
 int get autoDownloadLookAhead;/// How many automatic downloads to keep (2–20); the oldest go first.
 int get autoDownloadMaxKept;/// Wait for Wi-Fi before downloading automatically.
 bool get autoDownloadWifiOnly;/// The app's look, by name: 'system' (follow the device), 'light',
/// 'dark' or 'paper'. Each app maps the name to its themes; unknown
/// names read as 'system'.
 String get appearance;/// The interface's language, by code ('en', 'he'), or 'system' to follow
/// the device; unknown codes read as 'system'.
 String get language;/// The id of the catalog area being browsed (see `HomeData.areas`);
/// null until the listener chooses.
 String? get areaId;/// The [MediaRepresentation.version] preferred for every class that has
/// it; null for the original.
 String? get audioVersion;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.startDestination, _this.startDestination) || other.startDestination == _this.startDestination)&&(identical(other.autoplayNext, _this.autoplayNext) || other.autoplayNext == _this.autoplayNext)&&(identical(other.autoDownload, _this.autoDownload) || other.autoDownload == _this.autoDownload)&&(identical(other.autoDownloadLookAhead, _this.autoDownloadLookAhead) || other.autoDownloadLookAhead == _this.autoDownloadLookAhead)&&(identical(other.autoDownloadMaxKept, _this.autoDownloadMaxKept) || other.autoDownloadMaxKept == _this.autoDownloadMaxKept)&&(identical(other.autoDownloadWifiOnly, _this.autoDownloadWifiOnly) || other.autoDownloadWifiOnly == _this.autoDownloadWifiOnly)&&(identical(other.appearance, _this.appearance) || other.appearance == _this.appearance)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.areaId, _this.areaId) || other.areaId == _this.areaId)&&(identical(other.audioVersion, _this.audioVersion) || other.audioVersion == _this.audioVersion));
}


@override
int get hashCode {
  final _this = this as AppSettings;
  return Object.hash(runtimeType,_this.startDestination,_this.autoplayNext,_this.autoDownload,_this.autoDownloadLookAhead,_this.autoDownloadMaxKept,_this.autoDownloadWifiOnly,_this.appearance,_this.language,_this.areaId,_this.audioVersion);
}

@override
String toString() {
  final _this = this as AppSettings;
  return 'AppSettings(startDestination: ${_this.startDestination}, autoplayNext: ${_this.autoplayNext}, autoDownload: ${_this.autoDownload}, autoDownloadLookAhead: ${_this.autoDownloadLookAhead}, autoDownloadMaxKept: ${_this.autoDownloadMaxKept}, autoDownloadWifiOnly: ${_this.autoDownloadWifiOnly}, appearance: ${_this.appearance}, language: ${_this.language}, areaId: ${_this.areaId}, audioVersion: ${_this.audioVersion})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 String startDestination, bool autoplayNext, bool autoDownload, int autoDownloadLookAhead, int autoDownloadMaxKept, bool autoDownloadWifiOnly, String appearance, String language, String? areaId, String? audioVersion
});




}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startDestination = null,Object? autoplayNext = null,Object? autoDownload = null,Object? autoDownloadLookAhead = null,Object? autoDownloadMaxKept = null,Object? autoDownloadWifiOnly = null,Object? appearance = null,Object? language = null,Object? areaId = freezed,Object? audioVersion = freezed,}) {
  return _then(AppSettings(
startDestination: null == startDestination ? _self.startDestination : startDestination // ignore: cast_nullable_to_non_nullable
as String,autoplayNext: null == autoplayNext ? _self.autoplayNext : autoplayNext // ignore: cast_nullable_to_non_nullable
as bool,autoDownload: null == autoDownload ? _self.autoDownload : autoDownload // ignore: cast_nullable_to_non_nullable
as bool,autoDownloadLookAhead: null == autoDownloadLookAhead ? _self.autoDownloadLookAhead : autoDownloadLookAhead // ignore: cast_nullable_to_non_nullable
as int,autoDownloadMaxKept: null == autoDownloadMaxKept ? _self.autoDownloadMaxKept : autoDownloadMaxKept // ignore: cast_nullable_to_non_nullable
as int,autoDownloadWifiOnly: null == autoDownloadWifiOnly ? _self.autoDownloadWifiOnly : autoDownloadWifiOnly // ignore: cast_nullable_to_non_nullable
as bool,appearance: null == appearance ? _self.appearance : appearance // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,areaId: freezed == areaId ? _self.areaId : areaId // ignore: cast_nullable_to_non_nullable
as String?,audioVersion: freezed == audioVersion ? _self.audioVersion : audioVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String startDestination,  bool autoplayNext,  bool autoDownload,  int autoDownloadLookAhead,  int autoDownloadMaxKept,  bool autoDownloadWifiOnly,  String appearance,  String language,  String? areaId,  String? audioVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.startDestination,_that.autoplayNext,_that.autoDownload,_that.autoDownloadLookAhead,_that.autoDownloadMaxKept,_that.autoDownloadWifiOnly,_that.appearance,_that.language,_that.areaId,_that.audioVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String startDestination,  bool autoplayNext,  bool autoDownload,  int autoDownloadLookAhead,  int autoDownloadMaxKept,  bool autoDownloadWifiOnly,  String appearance,  String language,  String? areaId,  String? audioVersion)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.startDestination,_that.autoplayNext,_that.autoDownload,_that.autoDownloadLookAhead,_that.autoDownloadMaxKept,_that.autoDownloadWifiOnly,_that.appearance,_that.language,_that.areaId,_that.audioVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String startDestination,  bool autoplayNext,  bool autoDownload,  int autoDownloadLookAhead,  int autoDownloadMaxKept,  bool autoDownloadWifiOnly,  String appearance,  String language,  String? areaId,  String? audioVersion)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.startDestination,_that.autoplayNext,_that.autoDownload,_that.autoDownloadLookAhead,_that.autoDownloadMaxKept,_that.autoDownloadWifiOnly,_that.appearance,_that.language,_that.areaId,_that.audioVersion);case _:
  return null;

}
}

}

/// @nodoc


class _AppSettings implements AppSettings {
  const _AppSettings({this.startDestination = 'home', this.autoplayNext = true, this.autoDownload = false, this.autoDownloadLookAhead = 2, this.autoDownloadMaxKept = 10, this.autoDownloadWifiOnly = true, this.appearance = 'system', this.language = 'system', this.areaId, this.audioVersion});
  

@override@JsonKey() final  String startDestination;
@override@JsonKey() final  bool autoplayNext;
/// Download a class after a short listen, and the classes after it.
@override@JsonKey() final  bool autoDownload;
/// How many classes after the current one to download automatically
/// (0–5). Capped silently to one less than [autoDownloadMaxKept].
@override@JsonKey() final  int autoDownloadLookAhead;
/// How many automatic downloads to keep (2–20); the oldest go first.
@override@JsonKey() final  int autoDownloadMaxKept;
/// Wait for Wi-Fi before downloading automatically.
@override@JsonKey() final  bool autoDownloadWifiOnly;
/// The app's look, by name: 'system' (follow the device), 'light',
/// 'dark' or 'paper'. Each app maps the name to its themes; unknown
/// names read as 'system'.
@override@JsonKey() final  String appearance;
/// The interface's language, by code ('en', 'he'), or 'system' to follow
/// the device; unknown codes read as 'system'.
@override@JsonKey() final  String language;
/// The id of the catalog area being browsed (see `HomeData.areas`);
/// null until the listener chooses.
@override final  String? areaId;
/// The [MediaRepresentation.version] preferred for every class that has
/// it; null for the original.
@override final  String? audioVersion;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.startDestination, startDestination) || other.startDestination == startDestination)&&(identical(other.autoplayNext, autoplayNext) || other.autoplayNext == autoplayNext)&&(identical(other.autoDownload, autoDownload) || other.autoDownload == autoDownload)&&(identical(other.autoDownloadLookAhead, autoDownloadLookAhead) || other.autoDownloadLookAhead == autoDownloadLookAhead)&&(identical(other.autoDownloadMaxKept, autoDownloadMaxKept) || other.autoDownloadMaxKept == autoDownloadMaxKept)&&(identical(other.autoDownloadWifiOnly, autoDownloadWifiOnly) || other.autoDownloadWifiOnly == autoDownloadWifiOnly)&&(identical(other.appearance, appearance) || other.appearance == appearance)&&(identical(other.language, language) || other.language == language)&&(identical(other.areaId, areaId) || other.areaId == areaId)&&(identical(other.audioVersion, audioVersion) || other.audioVersion == audioVersion));
}


@override
int get hashCode {
    return Object.hash(runtimeType,startDestination,autoplayNext,autoDownload,autoDownloadLookAhead,autoDownloadMaxKept,autoDownloadWifiOnly,appearance,language,areaId,audioVersion);
}

@override
String toString() {
    return 'AppSettings(startDestination: $startDestination, autoplayNext: $autoplayNext, autoDownload: $autoDownload, autoDownloadLookAhead: $autoDownloadLookAhead, autoDownloadMaxKept: $autoDownloadMaxKept, autoDownloadWifiOnly: $autoDownloadWifiOnly, appearance: $appearance, language: $language, areaId: $areaId, audioVersion: $audioVersion)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 String startDestination, bool autoplayNext, bool autoDownload, int autoDownloadLookAhead, int autoDownloadMaxKept, bool autoDownloadWifiOnly, String appearance, String language, String? areaId, String? audioVersion
});




}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? startDestination = null,Object? autoplayNext = null,Object? autoDownload = null,Object? autoDownloadLookAhead = null,Object? autoDownloadMaxKept = null,Object? autoDownloadWifiOnly = null,Object? appearance = null,Object? language = null,Object? areaId = freezed,Object? audioVersion = freezed,}) {
  return _then(_AppSettings(
startDestination: null == startDestination ? _self.startDestination : startDestination // ignore: cast_nullable_to_non_nullable
as String,autoplayNext: null == autoplayNext ? _self.autoplayNext : autoplayNext // ignore: cast_nullable_to_non_nullable
as bool,autoDownload: null == autoDownload ? _self.autoDownload : autoDownload // ignore: cast_nullable_to_non_nullable
as bool,autoDownloadLookAhead: null == autoDownloadLookAhead ? _self.autoDownloadLookAhead : autoDownloadLookAhead // ignore: cast_nullable_to_non_nullable
as int,autoDownloadMaxKept: null == autoDownloadMaxKept ? _self.autoDownloadMaxKept : autoDownloadMaxKept // ignore: cast_nullable_to_non_nullable
as int,autoDownloadWifiOnly: null == autoDownloadWifiOnly ? _self.autoDownloadWifiOnly : autoDownloadWifiOnly // ignore: cast_nullable_to_non_nullable
as bool,appearance: null == appearance ? _self.appearance : appearance // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,areaId: freezed == areaId ? _self.areaId : areaId // ignore: cast_nullable_to_non_nullable
as String?,audioVersion: freezed == audioVersion ? _self.audioVersion : audioVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
