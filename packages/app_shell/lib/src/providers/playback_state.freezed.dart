// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playback_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$PlaybackState {
  Lecture? get currentLecture => throw _privateConstructorUsedError;
  MediaRepresentation? get currentMedia => throw _privateConstructorUsedError;
  bool get isPlaying => throw _privateConstructorUsedError;
  Duration get position => throw _privateConstructorUsedError;
  Duration? get duration => throw _privateConstructorUsedError;
  double get speed => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PlaybackStateCopyWith<PlaybackState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PlaybackStateCopyWith<$Res> {
  factory $PlaybackStateCopyWith(
    PlaybackState value,
    $Res Function(PlaybackState) then,
  ) = _$PlaybackStateCopyWithImpl<$Res, PlaybackState>;
  @useResult
  $Res call({
    Lecture? currentLecture,
    MediaRepresentation? currentMedia,
    bool isPlaying,
    Duration position,
    Duration? duration,
    double speed,
    bool isLoading,
  });

  $LectureCopyWith<$Res>? get currentLecture;
  $MediaRepresentationCopyWith<$Res>? get currentMedia;
}

/// @nodoc
class _$PlaybackStateCopyWithImpl<$Res, $Val extends PlaybackState>
    implements $PlaybackStateCopyWith<$Res> {
  _$PlaybackStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? currentLecture = freezed,
    Object? currentMedia = freezed,
    Object? isPlaying = null,
    Object? position = null,
    Object? duration = freezed,
    Object? speed = null,
    Object? isLoading = null,
  }) {
    return _then(
      _value.copyWith(
            currentLecture:
                freezed == currentLecture
                    ? _value.currentLecture
                    : currentLecture // ignore: cast_nullable_to_non_nullable
                        as Lecture?,
            currentMedia:
                freezed == currentMedia
                    ? _value.currentMedia
                    : currentMedia // ignore: cast_nullable_to_non_nullable
                        as MediaRepresentation?,
            isPlaying:
                null == isPlaying
                    ? _value.isPlaying
                    : isPlaying // ignore: cast_nullable_to_non_nullable
                        as bool,
            position:
                null == position
                    ? _value.position
                    : position // ignore: cast_nullable_to_non_nullable
                        as Duration,
            duration:
                freezed == duration
                    ? _value.duration
                    : duration // ignore: cast_nullable_to_non_nullable
                        as Duration?,
            speed:
                null == speed
                    ? _value.speed
                    : speed // ignore: cast_nullable_to_non_nullable
                        as double,
            isLoading:
                null == isLoading
                    ? _value.isLoading
                    : isLoading // ignore: cast_nullable_to_non_nullable
                        as bool,
          )
          as $Val,
    );
  }

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LectureCopyWith<$Res>? get currentLecture {
    if (_value.currentLecture == null) {
      return null;
    }

    return $LectureCopyWith<$Res>(_value.currentLecture!, (value) {
      return _then(_value.copyWith(currentLecture: value) as $Val);
    });
  }

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MediaRepresentationCopyWith<$Res>? get currentMedia {
    if (_value.currentMedia == null) {
      return null;
    }

    return $MediaRepresentationCopyWith<$Res>(_value.currentMedia!, (value) {
      return _then(_value.copyWith(currentMedia: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$PlaybackStateImplCopyWith<$Res>
    implements $PlaybackStateCopyWith<$Res> {
  factory _$$PlaybackStateImplCopyWith(
    _$PlaybackStateImpl value,
    $Res Function(_$PlaybackStateImpl) then,
  ) = __$$PlaybackStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    Lecture? currentLecture,
    MediaRepresentation? currentMedia,
    bool isPlaying,
    Duration position,
    Duration? duration,
    double speed,
    bool isLoading,
  });

  @override
  $LectureCopyWith<$Res>? get currentLecture;
  @override
  $MediaRepresentationCopyWith<$Res>? get currentMedia;
}

/// @nodoc
class __$$PlaybackStateImplCopyWithImpl<$Res>
    extends _$PlaybackStateCopyWithImpl<$Res, _$PlaybackStateImpl>
    implements _$$PlaybackStateImplCopyWith<$Res> {
  __$$PlaybackStateImplCopyWithImpl(
    _$PlaybackStateImpl _value,
    $Res Function(_$PlaybackStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? currentLecture = freezed,
    Object? currentMedia = freezed,
    Object? isPlaying = null,
    Object? position = null,
    Object? duration = freezed,
    Object? speed = null,
    Object? isLoading = null,
  }) {
    return _then(
      _$PlaybackStateImpl(
        currentLecture:
            freezed == currentLecture
                ? _value.currentLecture
                : currentLecture // ignore: cast_nullable_to_non_nullable
                    as Lecture?,
        currentMedia:
            freezed == currentMedia
                ? _value.currentMedia
                : currentMedia // ignore: cast_nullable_to_non_nullable
                    as MediaRepresentation?,
        isPlaying:
            null == isPlaying
                ? _value.isPlaying
                : isPlaying // ignore: cast_nullable_to_non_nullable
                    as bool,
        position:
            null == position
                ? _value.position
                : position // ignore: cast_nullable_to_non_nullable
                    as Duration,
        duration:
            freezed == duration
                ? _value.duration
                : duration // ignore: cast_nullable_to_non_nullable
                    as Duration?,
        speed:
            null == speed
                ? _value.speed
                : speed // ignore: cast_nullable_to_non_nullable
                    as double,
        isLoading:
            null == isLoading
                ? _value.isLoading
                : isLoading // ignore: cast_nullable_to_non_nullable
                    as bool,
      ),
    );
  }
}

/// @nodoc

class _$PlaybackStateImpl implements _PlaybackState {
  const _$PlaybackStateImpl({
    this.currentLecture,
    this.currentMedia,
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration,
    this.speed = 1.0,
    this.isLoading = false,
  });

  @override
  final Lecture? currentLecture;
  @override
  final MediaRepresentation? currentMedia;
  @override
  @JsonKey()
  final bool isPlaying;
  @override
  @JsonKey()
  final Duration position;
  @override
  final Duration? duration;
  @override
  @JsonKey()
  final double speed;
  @override
  @JsonKey()
  final bool isLoading;

  @override
  String toString() {
    return 'PlaybackState(currentLecture: $currentLecture, currentMedia: $currentMedia, isPlaying: $isPlaying, position: $position, duration: $duration, speed: $speed, isLoading: $isLoading)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlaybackStateImpl &&
            (identical(other.currentLecture, currentLecture) ||
                other.currentLecture == currentLecture) &&
            (identical(other.currentMedia, currentMedia) ||
                other.currentMedia == currentMedia) &&
            (identical(other.isPlaying, isPlaying) ||
                other.isPlaying == isPlaying) &&
            (identical(other.position, position) ||
                other.position == position) &&
            (identical(other.duration, duration) ||
                other.duration == duration) &&
            (identical(other.speed, speed) || other.speed == speed) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    currentLecture,
    currentMedia,
    isPlaying,
    position,
    duration,
    speed,
    isLoading,
  );

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PlaybackStateImplCopyWith<_$PlaybackStateImpl> get copyWith =>
      __$$PlaybackStateImplCopyWithImpl<_$PlaybackStateImpl>(this, _$identity);
}

abstract class _PlaybackState implements PlaybackState {
  const factory _PlaybackState({
    final Lecture? currentLecture,
    final MediaRepresentation? currentMedia,
    final bool isPlaying,
    final Duration position,
    final Duration? duration,
    final double speed,
    final bool isLoading,
  }) = _$PlaybackStateImpl;

  @override
  Lecture? get currentLecture;
  @override
  MediaRepresentation? get currentMedia;
  @override
  bool get isPlaying;
  @override
  Duration get position;
  @override
  Duration? get duration;
  @override
  double get speed;
  @override
  bool get isLoading;

  /// Create a copy of PlaybackState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PlaybackStateImplCopyWith<_$PlaybackStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
