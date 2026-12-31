// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playback_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaybackState {

 Lecture? get currentLecture; bool get isPlaying; Duration get position; Duration get duration; double get speed; bool get isLoading; String? get error;/// The series [currentLecture] is played in, if any (what "next" means
/// depends on it).
 String? get seriesId;/// The version of [currentLecture]'s audio that is loaded; null for the
/// original. A download can hold another than the one preferred.
 String? get audioVersion;/// When playback is to pause by itself; null while no timer is set.
 SleepTimer? get sleepTimer;/// The part being played, when it is parts of classes that play
/// ([PlaybackNotifier.playParts]) and not whole ones. [currentLecture] is
/// its class and [position] the place in that class.
 PlayingPart? get part;
/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaybackStateCopyWith<PlaybackState> get copyWith => _$PlaybackStateCopyWithImpl<PlaybackState>(this as PlaybackState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaybackState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaybackState&&(identical(other.currentLecture, _this.currentLecture) || other.currentLecture == _this.currentLecture)&&(identical(other.isPlaying, _this.isPlaying) || other.isPlaying == _this.isPlaying)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.speed, _this.speed) || other.speed == _this.speed)&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.seriesId, _this.seriesId) || other.seriesId == _this.seriesId)&&(identical(other.audioVersion, _this.audioVersion) || other.audioVersion == _this.audioVersion)&&(identical(other.sleepTimer, _this.sleepTimer) || other.sleepTimer == _this.sleepTimer)&&(identical(other.part, _this.part) || other.part == _this.part));
}


@override
int get hashCode {
  final _this = this as PlaybackState;
  return Object.hash(runtimeType,_this.currentLecture,_this.isPlaying,_this.position,_this.duration,_this.speed,_this.isLoading,_this.error,_this.seriesId,_this.audioVersion,_this.sleepTimer,_this.part);
}

@override
String toString() {
  final _this = this as PlaybackState;
  return 'PlaybackState(currentLecture: ${_this.currentLecture}, isPlaying: ${_this.isPlaying}, position: ${_this.position}, duration: ${_this.duration}, speed: ${_this.speed}, isLoading: ${_this.isLoading}, error: ${_this.error}, seriesId: ${_this.seriesId}, audioVersion: ${_this.audioVersion}, sleepTimer: ${_this.sleepTimer}, part: ${_this.part})';
}


}

/// @nodoc
abstract mixin class $PlaybackStateCopyWith<$Res>  {
  factory $PlaybackStateCopyWith(PlaybackState value, $Res Function(PlaybackState) _then) = _$PlaybackStateCopyWithImpl;
@useResult
$Res call({
 Lecture? currentLecture, bool isPlaying, Duration position, Duration duration, double speed, bool isLoading, String? error, String? seriesId, String? audioVersion, SleepTimer? sleepTimer, PlayingPart? part
});


$LectureCopyWith<$Res>? get currentLecture;

}
/// @nodoc
class _$PlaybackStateCopyWithImpl<$Res>
    implements $PlaybackStateCopyWith<$Res> {
  _$PlaybackStateCopyWithImpl(this._self, this._then);

  final PlaybackState _self;
  final $Res Function(PlaybackState) _then;

/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentLecture = freezed,Object? isPlaying = null,Object? position = null,Object? duration = null,Object? speed = null,Object? isLoading = null,Object? error = freezed,Object? seriesId = freezed,Object? audioVersion = freezed,Object? sleepTimer = freezed,Object? part = freezed,}) {
  return _then(PlaybackState(
currentLecture: freezed == currentLecture ? _self.currentLecture : currentLecture // ignore: cast_nullable_to_non_nullable
as Lecture?,isPlaying: null == isPlaying ? _self.isPlaying : isPlaying // ignore: cast_nullable_to_non_nullable
as bool,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Duration,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,seriesId: freezed == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as String?,audioVersion: freezed == audioVersion ? _self.audioVersion : audioVersion // ignore: cast_nullable_to_non_nullable
as String?,sleepTimer: freezed == sleepTimer ? _self.sleepTimer : sleepTimer // ignore: cast_nullable_to_non_nullable
as SleepTimer?,part: freezed == part ? _self.part : part // ignore: cast_nullable_to_non_nullable
as PlayingPart?,
  ));
}
/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LectureCopyWith<$Res>? get currentLecture {
    if (_self.currentLecture == null) {
    return null;
  }

  return $LectureCopyWith<$Res>(_self.currentLecture!, (value) {
    return _then(_self.copyWith(currentLecture: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlaybackState].
extension PlaybackStatePatterns on PlaybackState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaybackState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaybackState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaybackState value)  $default,){
final _that = this;
switch (_that) {
case _PlaybackState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaybackState value)?  $default,){
final _that = this;
switch (_that) {
case _PlaybackState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Lecture? currentLecture,  bool isPlaying,  Duration position,  Duration duration,  double speed,  bool isLoading,  String? error,  String? seriesId,  String? audioVersion,  SleepTimer? sleepTimer,  PlayingPart? part)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaybackState() when $default != null:
return $default(_that.currentLecture,_that.isPlaying,_that.position,_that.duration,_that.speed,_that.isLoading,_that.error,_that.seriesId,_that.audioVersion,_that.sleepTimer,_that.part);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Lecture? currentLecture,  bool isPlaying,  Duration position,  Duration duration,  double speed,  bool isLoading,  String? error,  String? seriesId,  String? audioVersion,  SleepTimer? sleepTimer,  PlayingPart? part)  $default,) {final _that = this;
switch (_that) {
case _PlaybackState():
return $default(_that.currentLecture,_that.isPlaying,_that.position,_that.duration,_that.speed,_that.isLoading,_that.error,_that.seriesId,_that.audioVersion,_that.sleepTimer,_that.part);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Lecture? currentLecture,  bool isPlaying,  Duration position,  Duration duration,  double speed,  bool isLoading,  String? error,  String? seriesId,  String? audioVersion,  SleepTimer? sleepTimer,  PlayingPart? part)?  $default,) {final _that = this;
switch (_that) {
case _PlaybackState() when $default != null:
return $default(_that.currentLecture,_that.isPlaying,_that.position,_that.duration,_that.speed,_that.isLoading,_that.error,_that.seriesId,_that.audioVersion,_that.sleepTimer,_that.part);case _:
  return null;

}
}

}

/// @nodoc


class _PlaybackState implements PlaybackState {
  const _PlaybackState({this.currentLecture, this.isPlaying = false, this.position = Duration.zero, this.duration = Duration.zero, this.speed = 1.0, this.isLoading = false, this.error, this.seriesId, this.audioVersion, this.sleepTimer, this.part});
  

@override final  Lecture? currentLecture;
@override@JsonKey() final  bool isPlaying;
@override@JsonKey() final  Duration position;
@override@JsonKey() final  Duration duration;
@override@JsonKey() final  double speed;
@override@JsonKey() final  bool isLoading;
@override final  String? error;
/// The series [currentLecture] is played in, if any (what "next" means
/// depends on it).
@override final  String? seriesId;
/// The version of [currentLecture]'s audio that is loaded; null for the
/// original. A download can hold another than the one preferred.
@override final  String? audioVersion;
/// When playback is to pause by itself; null while no timer is set.
@override final  SleepTimer? sleepTimer;
/// The part being played, when it is parts of classes that play
/// ([PlaybackNotifier.playParts]) and not whole ones. [currentLecture] is
/// its class and [position] the place in that class.
@override final  PlayingPart? part;

/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaybackStateCopyWith<_PlaybackState> get copyWith => __$PlaybackStateCopyWithImpl<_PlaybackState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaybackState&&(identical(other.currentLecture, currentLecture) || other.currentLecture == currentLecture)&&(identical(other.isPlaying, isPlaying) || other.isPlaying == isPlaying)&&(identical(other.position, position) || other.position == position)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.error, error) || other.error == error)&&(identical(other.seriesId, seriesId) || other.seriesId == seriesId)&&(identical(other.audioVersion, audioVersion) || other.audioVersion == audioVersion)&&(identical(other.sleepTimer, sleepTimer) || other.sleepTimer == sleepTimer)&&(identical(other.part, part) || other.part == part));
}


@override
int get hashCode {
    return Object.hash(runtimeType,currentLecture,isPlaying,position,duration,speed,isLoading,error,seriesId,audioVersion,sleepTimer,part);
}

@override
String toString() {
    return 'PlaybackState(currentLecture: $currentLecture, isPlaying: $isPlaying, position: $position, duration: $duration, speed: $speed, isLoading: $isLoading, error: $error, seriesId: $seriesId, audioVersion: $audioVersion, sleepTimer: $sleepTimer, part: $part)';
}


}

/// @nodoc
abstract mixin class _$PlaybackStateCopyWith<$Res> implements $PlaybackStateCopyWith<$Res> {
  factory _$PlaybackStateCopyWith(_PlaybackState value, $Res Function(_PlaybackState) _then) = __$PlaybackStateCopyWithImpl;
@override @useResult
$Res call({
 Lecture? currentLecture, bool isPlaying, Duration position, Duration duration, double speed, bool isLoading, String? error, String? seriesId, String? audioVersion, SleepTimer? sleepTimer, PlayingPart? part
});


@override $LectureCopyWith<$Res>? get currentLecture;

}
/// @nodoc
class __$PlaybackStateCopyWithImpl<$Res>
    implements _$PlaybackStateCopyWith<$Res> {
  __$PlaybackStateCopyWithImpl(this._self, this._then);

  final _PlaybackState _self;
  final $Res Function(_PlaybackState) _then;

/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentLecture = freezed,Object? isPlaying = null,Object? position = null,Object? duration = null,Object? speed = null,Object? isLoading = null,Object? error = freezed,Object? seriesId = freezed,Object? audioVersion = freezed,Object? sleepTimer = freezed,Object? part = freezed,}) {
  return _then(_PlaybackState(
currentLecture: freezed == currentLecture ? _self.currentLecture : currentLecture // ignore: cast_nullable_to_non_nullable
as Lecture?,isPlaying: null == isPlaying ? _self.isPlaying : isPlaying // ignore: cast_nullable_to_non_nullable
as bool,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Duration,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,seriesId: freezed == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as String?,audioVersion: freezed == audioVersion ? _self.audioVersion : audioVersion // ignore: cast_nullable_to_non_nullable
as String?,sleepTimer: freezed == sleepTimer ? _self.sleepTimer : sleepTimer // ignore: cast_nullable_to_non_nullable
as SleepTimer?,part: freezed == part ? _self.part : part // ignore: cast_nullable_to_non_nullable
as PlayingPart?,
  ));
}

/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LectureCopyWith<$Res>? get currentLecture {
    if (_self.currentLecture == null) {
    return null;
  }

  return $LectureCopyWith<$Res>(_self.currentLecture!, (value) {
    return _then(_self.copyWith(currentLecture: value));
  });
}
}

// dart format on
