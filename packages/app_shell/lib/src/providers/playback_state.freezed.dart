// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playback_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaybackState {

 Lecture? get currentLecture; MediaRepresentation? get currentMedia; bool get isPlaying; Duration get position; Duration? get duration; double get speed; bool get isLoading; String? get error; List<UserTarget> get breadcrumbTargets;
/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaybackStateCopyWith<PlaybackState> get copyWith => _$PlaybackStateCopyWithImpl<PlaybackState>(this as PlaybackState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaybackState&&(identical(other.currentLecture, currentLecture) || other.currentLecture == currentLecture)&&(identical(other.currentMedia, currentMedia) || other.currentMedia == currentMedia)&&(identical(other.isPlaying, isPlaying) || other.isPlaying == isPlaying)&&(identical(other.position, position) || other.position == position)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.error, error) || other.error == error)&&const DeepCollectionEquality().equals(other.breadcrumbTargets, breadcrumbTargets));
}


@override
int get hashCode => Object.hash(runtimeType,currentLecture,currentMedia,isPlaying,position,duration,speed,isLoading,error,const DeepCollectionEquality().hash(breadcrumbTargets));

@override
String toString() {
  return 'PlaybackState(currentLecture: $currentLecture, currentMedia: $currentMedia, isPlaying: $isPlaying, position: $position, duration: $duration, speed: $speed, isLoading: $isLoading, error: $error, breadcrumbTargets: $breadcrumbTargets)';
}


}

/// @nodoc
abstract mixin class $PlaybackStateCopyWith<$Res>  {
  factory $PlaybackStateCopyWith(PlaybackState value, $Res Function(PlaybackState) _then) = _$PlaybackStateCopyWithImpl;
@useResult
$Res call({
 Lecture? currentLecture, MediaRepresentation? currentMedia, bool isPlaying, Duration position, Duration? duration, double speed, bool isLoading, String? error, List<UserTarget> breadcrumbTargets
});


$LectureCopyWith<$Res>? get currentLecture;$MediaRepresentationCopyWith<$Res>? get currentMedia;

}
/// @nodoc
class _$PlaybackStateCopyWithImpl<$Res>
    implements $PlaybackStateCopyWith<$Res> {
  _$PlaybackStateCopyWithImpl(this._self, this._then);

  final PlaybackState _self;
  final $Res Function(PlaybackState) _then;

/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentLecture = freezed,Object? currentMedia = freezed,Object? isPlaying = null,Object? position = null,Object? duration = freezed,Object? speed = null,Object? isLoading = null,Object? error = freezed,Object? breadcrumbTargets = null,}) {
  return _then(_self.copyWith(
currentLecture: freezed == currentLecture ? _self.currentLecture : currentLecture // ignore: cast_nullable_to_non_nullable
as Lecture?,currentMedia: freezed == currentMedia ? _self.currentMedia : currentMedia // ignore: cast_nullable_to_non_nullable
as MediaRepresentation?,isPlaying: null == isPlaying ? _self.isPlaying : isPlaying // ignore: cast_nullable_to_non_nullable
as bool,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Duration,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,breadcrumbTargets: null == breadcrumbTargets ? _self.breadcrumbTargets : breadcrumbTargets // ignore: cast_nullable_to_non_nullable
as List<UserTarget>,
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
}/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRepresentationCopyWith<$Res>? get currentMedia {
    if (_self.currentMedia == null) {
    return null;
  }

  return $MediaRepresentationCopyWith<$Res>(_self.currentMedia!, (value) {
    return _then(_self.copyWith(currentMedia: value));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Lecture? currentLecture,  MediaRepresentation? currentMedia,  bool isPlaying,  Duration position,  Duration? duration,  double speed,  bool isLoading,  String? error,  List<UserTarget> breadcrumbTargets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaybackState() when $default != null:
return $default(_that.currentLecture,_that.currentMedia,_that.isPlaying,_that.position,_that.duration,_that.speed,_that.isLoading,_that.error,_that.breadcrumbTargets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Lecture? currentLecture,  MediaRepresentation? currentMedia,  bool isPlaying,  Duration position,  Duration? duration,  double speed,  bool isLoading,  String? error,  List<UserTarget> breadcrumbTargets)  $default,) {final _that = this;
switch (_that) {
case _PlaybackState():
return $default(_that.currentLecture,_that.currentMedia,_that.isPlaying,_that.position,_that.duration,_that.speed,_that.isLoading,_that.error,_that.breadcrumbTargets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Lecture? currentLecture,  MediaRepresentation? currentMedia,  bool isPlaying,  Duration position,  Duration? duration,  double speed,  bool isLoading,  String? error,  List<UserTarget> breadcrumbTargets)?  $default,) {final _that = this;
switch (_that) {
case _PlaybackState() when $default != null:
return $default(_that.currentLecture,_that.currentMedia,_that.isPlaying,_that.position,_that.duration,_that.speed,_that.isLoading,_that.error,_that.breadcrumbTargets);case _:
  return null;

}
}

}

/// @nodoc


class _PlaybackState implements PlaybackState {
  const _PlaybackState({this.currentLecture, this.currentMedia, this.isPlaying = false, this.position = Duration.zero, this.duration, this.speed = 1.0, this.isLoading = false, this.error, final  List<UserTarget> breadcrumbTargets = const <UserTarget>[]}): _breadcrumbTargets = breadcrumbTargets;
  

@override final  Lecture? currentLecture;
@override final  MediaRepresentation? currentMedia;
@override@JsonKey() final  bool isPlaying;
@override@JsonKey() final  Duration position;
@override final  Duration? duration;
@override@JsonKey() final  double speed;
@override@JsonKey() final  bool isLoading;
@override final  String? error;
 final  List<UserTarget> _breadcrumbTargets;
@override@JsonKey() List<UserTarget> get breadcrumbTargets {
  if (_breadcrumbTargets is EqualUnmodifiableListView) return _breadcrumbTargets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_breadcrumbTargets);
}


/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaybackStateCopyWith<_PlaybackState> get copyWith => __$PlaybackStateCopyWithImpl<_PlaybackState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaybackState&&(identical(other.currentLecture, currentLecture) || other.currentLecture == currentLecture)&&(identical(other.currentMedia, currentMedia) || other.currentMedia == currentMedia)&&(identical(other.isPlaying, isPlaying) || other.isPlaying == isPlaying)&&(identical(other.position, position) || other.position == position)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.error, error) || other.error == error)&&const DeepCollectionEquality().equals(other._breadcrumbTargets, _breadcrumbTargets));
}


@override
int get hashCode => Object.hash(runtimeType,currentLecture,currentMedia,isPlaying,position,duration,speed,isLoading,error,const DeepCollectionEquality().hash(_breadcrumbTargets));

@override
String toString() {
  return 'PlaybackState(currentLecture: $currentLecture, currentMedia: $currentMedia, isPlaying: $isPlaying, position: $position, duration: $duration, speed: $speed, isLoading: $isLoading, error: $error, breadcrumbTargets: $breadcrumbTargets)';
}


}

/// @nodoc
abstract mixin class _$PlaybackStateCopyWith<$Res> implements $PlaybackStateCopyWith<$Res> {
  factory _$PlaybackStateCopyWith(_PlaybackState value, $Res Function(_PlaybackState) _then) = __$PlaybackStateCopyWithImpl;
@override @useResult
$Res call({
 Lecture? currentLecture, MediaRepresentation? currentMedia, bool isPlaying, Duration position, Duration? duration, double speed, bool isLoading, String? error, List<UserTarget> breadcrumbTargets
});


@override $LectureCopyWith<$Res>? get currentLecture;@override $MediaRepresentationCopyWith<$Res>? get currentMedia;

}
/// @nodoc
class __$PlaybackStateCopyWithImpl<$Res>
    implements _$PlaybackStateCopyWith<$Res> {
  __$PlaybackStateCopyWithImpl(this._self, this._then);

  final _PlaybackState _self;
  final $Res Function(_PlaybackState) _then;

/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentLecture = freezed,Object? currentMedia = freezed,Object? isPlaying = null,Object? position = null,Object? duration = freezed,Object? speed = null,Object? isLoading = null,Object? error = freezed,Object? breadcrumbTargets = null,}) {
  return _then(_PlaybackState(
currentLecture: freezed == currentLecture ? _self.currentLecture : currentLecture // ignore: cast_nullable_to_non_nullable
as Lecture?,currentMedia: freezed == currentMedia ? _self.currentMedia : currentMedia // ignore: cast_nullable_to_non_nullable
as MediaRepresentation?,isPlaying: null == isPlaying ? _self.isPlaying : isPlaying // ignore: cast_nullable_to_non_nullable
as bool,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Duration,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,breadcrumbTargets: null == breadcrumbTargets ? _self._breadcrumbTargets : breadcrumbTargets // ignore: cast_nullable_to_non_nullable
as List<UserTarget>,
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
}/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRepresentationCopyWith<$Res>? get currentMedia {
    if (_self.currentMedia == null) {
    return null;
  }

  return $MediaRepresentationCopyWith<$Res>(_self.currentMedia!, (value) {
    return _then(_self.copyWith(currentMedia: value));
  });
}
}

// dart format on
