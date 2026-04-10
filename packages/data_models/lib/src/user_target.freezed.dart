// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_target.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

UserTarget _$UserTargetFromJson(Map<String, dynamic> json) {
  switch (json['runtimeType']) {
    case 'lecture':
      return LectureUserTarget.fromJson(json);
    case 'series':
      return SeriesUserTarget.fromJson(json);
    case 'navigationTag':
      return NavigationTagUserTarget.fromJson(json);
    case 'metaTag':
      return MetaTagUserTarget.fromJson(json);

    default:
      throw CheckedFromJsonException(
        json,
        'runtimeType',
        'UserTarget',
        'Invalid union type "${json['runtimeType']}"!',
      );
  }
}

/// @nodoc
mixin _$UserTarget {
  String get id => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String id) lecture,
    required TResult Function(String id) series,
    required TResult Function(String id) navigationTag,
    required TResult Function(String id) metaTag,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String id)? lecture,
    TResult? Function(String id)? series,
    TResult? Function(String id)? navigationTag,
    TResult? Function(String id)? metaTag,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String id)? lecture,
    TResult Function(String id)? series,
    TResult Function(String id)? navigationTag,
    TResult Function(String id)? metaTag,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LectureUserTarget value) lecture,
    required TResult Function(SeriesUserTarget value) series,
    required TResult Function(NavigationTagUserTarget value) navigationTag,
    required TResult Function(MetaTagUserTarget value) metaTag,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LectureUserTarget value)? lecture,
    TResult? Function(SeriesUserTarget value)? series,
    TResult? Function(NavigationTagUserTarget value)? navigationTag,
    TResult? Function(MetaTagUserTarget value)? metaTag,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LectureUserTarget value)? lecture,
    TResult Function(SeriesUserTarget value)? series,
    TResult Function(NavigationTagUserTarget value)? navigationTag,
    TResult Function(MetaTagUserTarget value)? metaTag,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;

  /// Serializes this UserTarget to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserTarget
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserTargetCopyWith<UserTarget> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserTargetCopyWith<$Res> {
  factory $UserTargetCopyWith(
    UserTarget value,
    $Res Function(UserTarget) then,
  ) = _$UserTargetCopyWithImpl<$Res, UserTarget>;
  @useResult
  $Res call({String id});
}

/// @nodoc
class _$UserTargetCopyWithImpl<$Res, $Val extends UserTarget>
    implements $UserTargetCopyWith<$Res> {
  _$UserTargetCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserTarget
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? id = null}) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$LectureUserTargetImplCopyWith<$Res>
    implements $UserTargetCopyWith<$Res> {
  factory _$$LectureUserTargetImplCopyWith(
    _$LectureUserTargetImpl value,
    $Res Function(_$LectureUserTargetImpl) then,
  ) = __$$LectureUserTargetImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id});
}

/// @nodoc
class __$$LectureUserTargetImplCopyWithImpl<$Res>
    extends _$UserTargetCopyWithImpl<$Res, _$LectureUserTargetImpl>
    implements _$$LectureUserTargetImplCopyWith<$Res> {
  __$$LectureUserTargetImplCopyWithImpl(
    _$LectureUserTargetImpl _value,
    $Res Function(_$LectureUserTargetImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of UserTarget
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? id = null}) {
    return _then(
      _$LectureUserTargetImpl(
        null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$LectureUserTargetImpl extends LectureUserTarget {
  const _$LectureUserTargetImpl(this.id, {final String? $type})
    : $type = $type ?? 'lecture',
      super._();

  factory _$LectureUserTargetImpl.fromJson(Map<String, dynamic> json) =>
      _$$LectureUserTargetImplFromJson(json);

  @override
  final String id;

  @JsonKey(name: 'runtimeType')
  final String $type;

  @override
  String toString() {
    return 'UserTarget.lecture(id: $id)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LectureUserTargetImpl &&
            (identical(other.id, id) || other.id == id));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id);

  /// Create a copy of UserTarget
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LectureUserTargetImplCopyWith<_$LectureUserTargetImpl> get copyWith =>
      __$$LectureUserTargetImplCopyWithImpl<_$LectureUserTargetImpl>(
        this,
        _$identity,
      );

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String id) lecture,
    required TResult Function(String id) series,
    required TResult Function(String id) navigationTag,
    required TResult Function(String id) metaTag,
  }) {
    return lecture(id);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String id)? lecture,
    TResult? Function(String id)? series,
    TResult? Function(String id)? navigationTag,
    TResult? Function(String id)? metaTag,
  }) {
    return lecture?.call(id);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String id)? lecture,
    TResult Function(String id)? series,
    TResult Function(String id)? navigationTag,
    TResult Function(String id)? metaTag,
    required TResult orElse(),
  }) {
    if (lecture != null) {
      return lecture(id);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LectureUserTarget value) lecture,
    required TResult Function(SeriesUserTarget value) series,
    required TResult Function(NavigationTagUserTarget value) navigationTag,
    required TResult Function(MetaTagUserTarget value) metaTag,
  }) {
    return lecture(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LectureUserTarget value)? lecture,
    TResult? Function(SeriesUserTarget value)? series,
    TResult? Function(NavigationTagUserTarget value)? navigationTag,
    TResult? Function(MetaTagUserTarget value)? metaTag,
  }) {
    return lecture?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LectureUserTarget value)? lecture,
    TResult Function(SeriesUserTarget value)? series,
    TResult Function(NavigationTagUserTarget value)? navigationTag,
    TResult Function(MetaTagUserTarget value)? metaTag,
    required TResult orElse(),
  }) {
    if (lecture != null) {
      return lecture(this);
    }
    return orElse();
  }

  @override
  Map<String, dynamic> toJson() {
    return _$$LectureUserTargetImplToJson(this);
  }
}

abstract class LectureUserTarget extends UserTarget {
  const factory LectureUserTarget(final String id) = _$LectureUserTargetImpl;
  const LectureUserTarget._() : super._();

  factory LectureUserTarget.fromJson(Map<String, dynamic> json) =
      _$LectureUserTargetImpl.fromJson;

  @override
  String get id;

  /// Create a copy of UserTarget
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LectureUserTargetImplCopyWith<_$LectureUserTargetImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SeriesUserTargetImplCopyWith<$Res>
    implements $UserTargetCopyWith<$Res> {
  factory _$$SeriesUserTargetImplCopyWith(
    _$SeriesUserTargetImpl value,
    $Res Function(_$SeriesUserTargetImpl) then,
  ) = __$$SeriesUserTargetImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id});
}

/// @nodoc
class __$$SeriesUserTargetImplCopyWithImpl<$Res>
    extends _$UserTargetCopyWithImpl<$Res, _$SeriesUserTargetImpl>
    implements _$$SeriesUserTargetImplCopyWith<$Res> {
  __$$SeriesUserTargetImplCopyWithImpl(
    _$SeriesUserTargetImpl _value,
    $Res Function(_$SeriesUserTargetImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of UserTarget
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? id = null}) {
    return _then(
      _$SeriesUserTargetImpl(
        null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$SeriesUserTargetImpl extends SeriesUserTarget {
  const _$SeriesUserTargetImpl(this.id, {final String? $type})
    : $type = $type ?? 'series',
      super._();

  factory _$SeriesUserTargetImpl.fromJson(Map<String, dynamic> json) =>
      _$$SeriesUserTargetImplFromJson(json);

  @override
  final String id;

  @JsonKey(name: 'runtimeType')
  final String $type;

  @override
  String toString() {
    return 'UserTarget.series(id: $id)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SeriesUserTargetImpl &&
            (identical(other.id, id) || other.id == id));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id);

  /// Create a copy of UserTarget
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SeriesUserTargetImplCopyWith<_$SeriesUserTargetImpl> get copyWith =>
      __$$SeriesUserTargetImplCopyWithImpl<_$SeriesUserTargetImpl>(
        this,
        _$identity,
      );

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String id) lecture,
    required TResult Function(String id) series,
    required TResult Function(String id) navigationTag,
    required TResult Function(String id) metaTag,
  }) {
    return series(id);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String id)? lecture,
    TResult? Function(String id)? series,
    TResult? Function(String id)? navigationTag,
    TResult? Function(String id)? metaTag,
  }) {
    return series?.call(id);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String id)? lecture,
    TResult Function(String id)? series,
    TResult Function(String id)? navigationTag,
    TResult Function(String id)? metaTag,
    required TResult orElse(),
  }) {
    if (series != null) {
      return series(id);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LectureUserTarget value) lecture,
    required TResult Function(SeriesUserTarget value) series,
    required TResult Function(NavigationTagUserTarget value) navigationTag,
    required TResult Function(MetaTagUserTarget value) metaTag,
  }) {
    return series(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LectureUserTarget value)? lecture,
    TResult? Function(SeriesUserTarget value)? series,
    TResult? Function(NavigationTagUserTarget value)? navigationTag,
    TResult? Function(MetaTagUserTarget value)? metaTag,
  }) {
    return series?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LectureUserTarget value)? lecture,
    TResult Function(SeriesUserTarget value)? series,
    TResult Function(NavigationTagUserTarget value)? navigationTag,
    TResult Function(MetaTagUserTarget value)? metaTag,
    required TResult orElse(),
  }) {
    if (series != null) {
      return series(this);
    }
    return orElse();
  }

  @override
  Map<String, dynamic> toJson() {
    return _$$SeriesUserTargetImplToJson(this);
  }
}

abstract class SeriesUserTarget extends UserTarget {
  const factory SeriesUserTarget(final String id) = _$SeriesUserTargetImpl;
  const SeriesUserTarget._() : super._();

  factory SeriesUserTarget.fromJson(Map<String, dynamic> json) =
      _$SeriesUserTargetImpl.fromJson;

  @override
  String get id;

  /// Create a copy of UserTarget
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SeriesUserTargetImplCopyWith<_$SeriesUserTargetImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$NavigationTagUserTargetImplCopyWith<$Res>
    implements $UserTargetCopyWith<$Res> {
  factory _$$NavigationTagUserTargetImplCopyWith(
    _$NavigationTagUserTargetImpl value,
    $Res Function(_$NavigationTagUserTargetImpl) then,
  ) = __$$NavigationTagUserTargetImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id});
}

/// @nodoc
class __$$NavigationTagUserTargetImplCopyWithImpl<$Res>
    extends _$UserTargetCopyWithImpl<$Res, _$NavigationTagUserTargetImpl>
    implements _$$NavigationTagUserTargetImplCopyWith<$Res> {
  __$$NavigationTagUserTargetImplCopyWithImpl(
    _$NavigationTagUserTargetImpl _value,
    $Res Function(_$NavigationTagUserTargetImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of UserTarget
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? id = null}) {
    return _then(
      _$NavigationTagUserTargetImpl(
        null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$NavigationTagUserTargetImpl extends NavigationTagUserTarget {
  const _$NavigationTagUserTargetImpl(this.id, {final String? $type})
    : $type = $type ?? 'navigationTag',
      super._();

  factory _$NavigationTagUserTargetImpl.fromJson(Map<String, dynamic> json) =>
      _$$NavigationTagUserTargetImplFromJson(json);

  @override
  final String id;

  @JsonKey(name: 'runtimeType')
  final String $type;

  @override
  String toString() {
    return 'UserTarget.navigationTag(id: $id)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NavigationTagUserTargetImpl &&
            (identical(other.id, id) || other.id == id));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id);

  /// Create a copy of UserTarget
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NavigationTagUserTargetImplCopyWith<_$NavigationTagUserTargetImpl>
  get copyWith => __$$NavigationTagUserTargetImplCopyWithImpl<
    _$NavigationTagUserTargetImpl
  >(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String id) lecture,
    required TResult Function(String id) series,
    required TResult Function(String id) navigationTag,
    required TResult Function(String id) metaTag,
  }) {
    return navigationTag(id);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String id)? lecture,
    TResult? Function(String id)? series,
    TResult? Function(String id)? navigationTag,
    TResult? Function(String id)? metaTag,
  }) {
    return navigationTag?.call(id);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String id)? lecture,
    TResult Function(String id)? series,
    TResult Function(String id)? navigationTag,
    TResult Function(String id)? metaTag,
    required TResult orElse(),
  }) {
    if (navigationTag != null) {
      return navigationTag(id);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LectureUserTarget value) lecture,
    required TResult Function(SeriesUserTarget value) series,
    required TResult Function(NavigationTagUserTarget value) navigationTag,
    required TResult Function(MetaTagUserTarget value) metaTag,
  }) {
    return navigationTag(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LectureUserTarget value)? lecture,
    TResult? Function(SeriesUserTarget value)? series,
    TResult? Function(NavigationTagUserTarget value)? navigationTag,
    TResult? Function(MetaTagUserTarget value)? metaTag,
  }) {
    return navigationTag?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LectureUserTarget value)? lecture,
    TResult Function(SeriesUserTarget value)? series,
    TResult Function(NavigationTagUserTarget value)? navigationTag,
    TResult Function(MetaTagUserTarget value)? metaTag,
    required TResult orElse(),
  }) {
    if (navigationTag != null) {
      return navigationTag(this);
    }
    return orElse();
  }

  @override
  Map<String, dynamic> toJson() {
    return _$$NavigationTagUserTargetImplToJson(this);
  }
}

abstract class NavigationTagUserTarget extends UserTarget {
  const factory NavigationTagUserTarget(final String id) =
      _$NavigationTagUserTargetImpl;
  const NavigationTagUserTarget._() : super._();

  factory NavigationTagUserTarget.fromJson(Map<String, dynamic> json) =
      _$NavigationTagUserTargetImpl.fromJson;

  @override
  String get id;

  /// Create a copy of UserTarget
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NavigationTagUserTargetImplCopyWith<_$NavigationTagUserTargetImpl>
  get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$MetaTagUserTargetImplCopyWith<$Res>
    implements $UserTargetCopyWith<$Res> {
  factory _$$MetaTagUserTargetImplCopyWith(
    _$MetaTagUserTargetImpl value,
    $Res Function(_$MetaTagUserTargetImpl) then,
  ) = __$$MetaTagUserTargetImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id});
}

/// @nodoc
class __$$MetaTagUserTargetImplCopyWithImpl<$Res>
    extends _$UserTargetCopyWithImpl<$Res, _$MetaTagUserTargetImpl>
    implements _$$MetaTagUserTargetImplCopyWith<$Res> {
  __$$MetaTagUserTargetImplCopyWithImpl(
    _$MetaTagUserTargetImpl _value,
    $Res Function(_$MetaTagUserTargetImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of UserTarget
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? id = null}) {
    return _then(
      _$MetaTagUserTargetImpl(
        null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$MetaTagUserTargetImpl extends MetaTagUserTarget {
  const _$MetaTagUserTargetImpl(this.id, {final String? $type})
    : $type = $type ?? 'metaTag',
      super._();

  factory _$MetaTagUserTargetImpl.fromJson(Map<String, dynamic> json) =>
      _$$MetaTagUserTargetImplFromJson(json);

  @override
  final String id;

  @JsonKey(name: 'runtimeType')
  final String $type;

  @override
  String toString() {
    return 'UserTarget.metaTag(id: $id)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MetaTagUserTargetImpl &&
            (identical(other.id, id) || other.id == id));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id);

  /// Create a copy of UserTarget
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MetaTagUserTargetImplCopyWith<_$MetaTagUserTargetImpl> get copyWith =>
      __$$MetaTagUserTargetImplCopyWithImpl<_$MetaTagUserTargetImpl>(
        this,
        _$identity,
      );

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String id) lecture,
    required TResult Function(String id) series,
    required TResult Function(String id) navigationTag,
    required TResult Function(String id) metaTag,
  }) {
    return metaTag(id);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String id)? lecture,
    TResult? Function(String id)? series,
    TResult? Function(String id)? navigationTag,
    TResult? Function(String id)? metaTag,
  }) {
    return metaTag?.call(id);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String id)? lecture,
    TResult Function(String id)? series,
    TResult Function(String id)? navigationTag,
    TResult Function(String id)? metaTag,
    required TResult orElse(),
  }) {
    if (metaTag != null) {
      return metaTag(id);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LectureUserTarget value) lecture,
    required TResult Function(SeriesUserTarget value) series,
    required TResult Function(NavigationTagUserTarget value) navigationTag,
    required TResult Function(MetaTagUserTarget value) metaTag,
  }) {
    return metaTag(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LectureUserTarget value)? lecture,
    TResult? Function(SeriesUserTarget value)? series,
    TResult? Function(NavigationTagUserTarget value)? navigationTag,
    TResult? Function(MetaTagUserTarget value)? metaTag,
  }) {
    return metaTag?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LectureUserTarget value)? lecture,
    TResult Function(SeriesUserTarget value)? series,
    TResult Function(NavigationTagUserTarget value)? navigationTag,
    TResult Function(MetaTagUserTarget value)? metaTag,
    required TResult orElse(),
  }) {
    if (metaTag != null) {
      return metaTag(this);
    }
    return orElse();
  }

  @override
  Map<String, dynamic> toJson() {
    return _$$MetaTagUserTargetImplToJson(this);
  }
}

abstract class MetaTagUserTarget extends UserTarget {
  const factory MetaTagUserTarget(final String id) = _$MetaTagUserTargetImpl;
  const MetaTagUserTarget._() : super._();

  factory MetaTagUserTarget.fromJson(Map<String, dynamic> json) =
      _$MetaTagUserTargetImpl.fromJson;

  @override
  String get id;

  /// Create a copy of UserTarget
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MetaTagUserTargetImplCopyWith<_$MetaTagUserTargetImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
