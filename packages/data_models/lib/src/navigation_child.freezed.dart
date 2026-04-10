// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'navigation_child.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$NavigationChild {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(NavigationTag tag) subTag,
    required TResult Function(Lecture lecture) lecture,
    required TResult Function(Series series) series,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(NavigationTag tag)? subTag,
    TResult? Function(Lecture lecture)? lecture,
    TResult? Function(Series series)? series,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(NavigationTag tag)? subTag,
    TResult Function(Lecture lecture)? lecture,
    TResult Function(Series series)? series,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(SubTagChild value) subTag,
    required TResult Function(LectureChild value) lecture,
    required TResult Function(SeriesChild value) series,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(SubTagChild value)? subTag,
    TResult? Function(LectureChild value)? lecture,
    TResult? Function(SeriesChild value)? series,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(SubTagChild value)? subTag,
    TResult Function(LectureChild value)? lecture,
    TResult Function(SeriesChild value)? series,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NavigationChildCopyWith<$Res> {
  factory $NavigationChildCopyWith(
    NavigationChild value,
    $Res Function(NavigationChild) then,
  ) = _$NavigationChildCopyWithImpl<$Res, NavigationChild>;
}

/// @nodoc
class _$NavigationChildCopyWithImpl<$Res, $Val extends NavigationChild>
    implements $NavigationChildCopyWith<$Res> {
  _$NavigationChildCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NavigationChild
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$SubTagChildImplCopyWith<$Res> {
  factory _$$SubTagChildImplCopyWith(
    _$SubTagChildImpl value,
    $Res Function(_$SubTagChildImpl) then,
  ) = __$$SubTagChildImplCopyWithImpl<$Res>;
  @useResult
  $Res call({NavigationTag tag});

  $NavigationTagCopyWith<$Res> get tag;
}

/// @nodoc
class __$$SubTagChildImplCopyWithImpl<$Res>
    extends _$NavigationChildCopyWithImpl<$Res, _$SubTagChildImpl>
    implements _$$SubTagChildImplCopyWith<$Res> {
  __$$SubTagChildImplCopyWithImpl(
    _$SubTagChildImpl _value,
    $Res Function(_$SubTagChildImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NavigationChild
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? tag = null}) {
    return _then(
      _$SubTagChildImpl(
        null == tag
            ? _value.tag
            : tag // ignore: cast_nullable_to_non_nullable
                as NavigationTag,
      ),
    );
  }

  /// Create a copy of NavigationChild
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $NavigationTagCopyWith<$Res> get tag {
    return $NavigationTagCopyWith<$Res>(_value.tag, (value) {
      return _then(_value.copyWith(tag: value));
    });
  }
}

/// @nodoc

class _$SubTagChildImpl implements SubTagChild {
  const _$SubTagChildImpl(this.tag);

  @override
  final NavigationTag tag;

  @override
  String toString() {
    return 'NavigationChild.subTag(tag: $tag)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SubTagChildImpl &&
            (identical(other.tag, tag) || other.tag == tag));
  }

  @override
  int get hashCode => Object.hash(runtimeType, tag);

  /// Create a copy of NavigationChild
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SubTagChildImplCopyWith<_$SubTagChildImpl> get copyWith =>
      __$$SubTagChildImplCopyWithImpl<_$SubTagChildImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(NavigationTag tag) subTag,
    required TResult Function(Lecture lecture) lecture,
    required TResult Function(Series series) series,
  }) {
    return subTag(tag);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(NavigationTag tag)? subTag,
    TResult? Function(Lecture lecture)? lecture,
    TResult? Function(Series series)? series,
  }) {
    return subTag?.call(tag);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(NavigationTag tag)? subTag,
    TResult Function(Lecture lecture)? lecture,
    TResult Function(Series series)? series,
    required TResult orElse(),
  }) {
    if (subTag != null) {
      return subTag(tag);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(SubTagChild value) subTag,
    required TResult Function(LectureChild value) lecture,
    required TResult Function(SeriesChild value) series,
  }) {
    return subTag(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(SubTagChild value)? subTag,
    TResult? Function(LectureChild value)? lecture,
    TResult? Function(SeriesChild value)? series,
  }) {
    return subTag?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(SubTagChild value)? subTag,
    TResult Function(LectureChild value)? lecture,
    TResult Function(SeriesChild value)? series,
    required TResult orElse(),
  }) {
    if (subTag != null) {
      return subTag(this);
    }
    return orElse();
  }
}

abstract class SubTagChild implements NavigationChild {
  const factory SubTagChild(final NavigationTag tag) = _$SubTagChildImpl;

  NavigationTag get tag;

  /// Create a copy of NavigationChild
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SubTagChildImplCopyWith<_$SubTagChildImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$LectureChildImplCopyWith<$Res> {
  factory _$$LectureChildImplCopyWith(
    _$LectureChildImpl value,
    $Res Function(_$LectureChildImpl) then,
  ) = __$$LectureChildImplCopyWithImpl<$Res>;
  @useResult
  $Res call({Lecture lecture});

  $LectureCopyWith<$Res> get lecture;
}

/// @nodoc
class __$$LectureChildImplCopyWithImpl<$Res>
    extends _$NavigationChildCopyWithImpl<$Res, _$LectureChildImpl>
    implements _$$LectureChildImplCopyWith<$Res> {
  __$$LectureChildImplCopyWithImpl(
    _$LectureChildImpl _value,
    $Res Function(_$LectureChildImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NavigationChild
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? lecture = null}) {
    return _then(
      _$LectureChildImpl(
        null == lecture
            ? _value.lecture
            : lecture // ignore: cast_nullable_to_non_nullable
                as Lecture,
      ),
    );
  }

  /// Create a copy of NavigationChild
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LectureCopyWith<$Res> get lecture {
    return $LectureCopyWith<$Res>(_value.lecture, (value) {
      return _then(_value.copyWith(lecture: value));
    });
  }
}

/// @nodoc

class _$LectureChildImpl implements LectureChild {
  const _$LectureChildImpl(this.lecture);

  @override
  final Lecture lecture;

  @override
  String toString() {
    return 'NavigationChild.lecture(lecture: $lecture)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LectureChildImpl &&
            (identical(other.lecture, lecture) || other.lecture == lecture));
  }

  @override
  int get hashCode => Object.hash(runtimeType, lecture);

  /// Create a copy of NavigationChild
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LectureChildImplCopyWith<_$LectureChildImpl> get copyWith =>
      __$$LectureChildImplCopyWithImpl<_$LectureChildImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(NavigationTag tag) subTag,
    required TResult Function(Lecture lecture) lecture,
    required TResult Function(Series series) series,
  }) {
    return lecture(this.lecture);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(NavigationTag tag)? subTag,
    TResult? Function(Lecture lecture)? lecture,
    TResult? Function(Series series)? series,
  }) {
    return lecture?.call(this.lecture);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(NavigationTag tag)? subTag,
    TResult Function(Lecture lecture)? lecture,
    TResult Function(Series series)? series,
    required TResult orElse(),
  }) {
    if (lecture != null) {
      return lecture(this.lecture);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(SubTagChild value) subTag,
    required TResult Function(LectureChild value) lecture,
    required TResult Function(SeriesChild value) series,
  }) {
    return lecture(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(SubTagChild value)? subTag,
    TResult? Function(LectureChild value)? lecture,
    TResult? Function(SeriesChild value)? series,
  }) {
    return lecture?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(SubTagChild value)? subTag,
    TResult Function(LectureChild value)? lecture,
    TResult Function(SeriesChild value)? series,
    required TResult orElse(),
  }) {
    if (lecture != null) {
      return lecture(this);
    }
    return orElse();
  }
}

abstract class LectureChild implements NavigationChild {
  const factory LectureChild(final Lecture lecture) = _$LectureChildImpl;

  Lecture get lecture;

  /// Create a copy of NavigationChild
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LectureChildImplCopyWith<_$LectureChildImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SeriesChildImplCopyWith<$Res> {
  factory _$$SeriesChildImplCopyWith(
    _$SeriesChildImpl value,
    $Res Function(_$SeriesChildImpl) then,
  ) = __$$SeriesChildImplCopyWithImpl<$Res>;
  @useResult
  $Res call({Series series});

  $SeriesCopyWith<$Res> get series;
}

/// @nodoc
class __$$SeriesChildImplCopyWithImpl<$Res>
    extends _$NavigationChildCopyWithImpl<$Res, _$SeriesChildImpl>
    implements _$$SeriesChildImplCopyWith<$Res> {
  __$$SeriesChildImplCopyWithImpl(
    _$SeriesChildImpl _value,
    $Res Function(_$SeriesChildImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NavigationChild
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? series = null}) {
    return _then(
      _$SeriesChildImpl(
        null == series
            ? _value.series
            : series // ignore: cast_nullable_to_non_nullable
                as Series,
      ),
    );
  }

  /// Create a copy of NavigationChild
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SeriesCopyWith<$Res> get series {
    return $SeriesCopyWith<$Res>(_value.series, (value) {
      return _then(_value.copyWith(series: value));
    });
  }
}

/// @nodoc

class _$SeriesChildImpl implements SeriesChild {
  const _$SeriesChildImpl(this.series);

  @override
  final Series series;

  @override
  String toString() {
    return 'NavigationChild.series(series: $series)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SeriesChildImpl &&
            (identical(other.series, series) || other.series == series));
  }

  @override
  int get hashCode => Object.hash(runtimeType, series);

  /// Create a copy of NavigationChild
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SeriesChildImplCopyWith<_$SeriesChildImpl> get copyWith =>
      __$$SeriesChildImplCopyWithImpl<_$SeriesChildImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(NavigationTag tag) subTag,
    required TResult Function(Lecture lecture) lecture,
    required TResult Function(Series series) series,
  }) {
    return series(this.series);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(NavigationTag tag)? subTag,
    TResult? Function(Lecture lecture)? lecture,
    TResult? Function(Series series)? series,
  }) {
    return series?.call(this.series);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(NavigationTag tag)? subTag,
    TResult Function(Lecture lecture)? lecture,
    TResult Function(Series series)? series,
    required TResult orElse(),
  }) {
    if (series != null) {
      return series(this.series);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(SubTagChild value) subTag,
    required TResult Function(LectureChild value) lecture,
    required TResult Function(SeriesChild value) series,
  }) {
    return series(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(SubTagChild value)? subTag,
    TResult? Function(LectureChild value)? lecture,
    TResult? Function(SeriesChild value)? series,
  }) {
    return series?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(SubTagChild value)? subTag,
    TResult Function(LectureChild value)? lecture,
    TResult Function(SeriesChild value)? series,
    required TResult orElse(),
  }) {
    if (series != null) {
      return series(this);
    }
    return orElse();
  }
}

abstract class SeriesChild implements NavigationChild {
  const factory SeriesChild(final Series series) = _$SeriesChildImpl;

  Series get series;

  /// Create a copy of NavigationChild
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SeriesChildImplCopyWith<_$SeriesChildImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
