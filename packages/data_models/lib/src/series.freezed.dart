// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'series.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Series _$SeriesFromJson(Map<String, dynamic> json) {
  return _Series.fromJson(json);
}

/// @nodoc
mixin _$Series {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get subtitle => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  List<String> get lectureRefs => throw _privateConstructorUsedError;
  List<ParentRef> get navigationTags => throw _privateConstructorUsedError;
  List<String> get metaTagIds => throw _privateConstructorUsedError;

  /// Serializes this Series to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Series
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SeriesCopyWith<Series> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SeriesCopyWith<$Res> {
  factory $SeriesCopyWith(Series value, $Res Function(Series) then) =
      _$SeriesCopyWithImpl<$Res, Series>;
  @useResult
  $Res call({
    String id,
    String title,
    String? subtitle,
    String? description,
    List<String> lectureRefs,
    List<ParentRef> navigationTags,
    List<String> metaTagIds,
  });
}

/// @nodoc
class _$SeriesCopyWithImpl<$Res, $Val extends Series>
    implements $SeriesCopyWith<$Res> {
  _$SeriesCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Series
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? subtitle = freezed,
    Object? description = freezed,
    Object? lectureRefs = null,
    Object? navigationTags = null,
    Object? metaTagIds = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            title:
                null == title
                    ? _value.title
                    : title // ignore: cast_nullable_to_non_nullable
                        as String,
            subtitle:
                freezed == subtitle
                    ? _value.subtitle
                    : subtitle // ignore: cast_nullable_to_non_nullable
                        as String?,
            description:
                freezed == description
                    ? _value.description
                    : description // ignore: cast_nullable_to_non_nullable
                        as String?,
            lectureRefs:
                null == lectureRefs
                    ? _value.lectureRefs
                    : lectureRefs // ignore: cast_nullable_to_non_nullable
                        as List<String>,
            navigationTags:
                null == navigationTags
                    ? _value.navigationTags
                    : navigationTags // ignore: cast_nullable_to_non_nullable
                        as List<ParentRef>,
            metaTagIds:
                null == metaTagIds
                    ? _value.metaTagIds
                    : metaTagIds // ignore: cast_nullable_to_non_nullable
                        as List<String>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SeriesImplCopyWith<$Res> implements $SeriesCopyWith<$Res> {
  factory _$$SeriesImplCopyWith(
    _$SeriesImpl value,
    $Res Function(_$SeriesImpl) then,
  ) = __$$SeriesImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String? subtitle,
    String? description,
    List<String> lectureRefs,
    List<ParentRef> navigationTags,
    List<String> metaTagIds,
  });
}

/// @nodoc
class __$$SeriesImplCopyWithImpl<$Res>
    extends _$SeriesCopyWithImpl<$Res, _$SeriesImpl>
    implements _$$SeriesImplCopyWith<$Res> {
  __$$SeriesImplCopyWithImpl(
    _$SeriesImpl _value,
    $Res Function(_$SeriesImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Series
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? subtitle = freezed,
    Object? description = freezed,
    Object? lectureRefs = null,
    Object? navigationTags = null,
    Object? metaTagIds = null,
  }) {
    return _then(
      _$SeriesImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        title:
            null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                    as String,
        subtitle:
            freezed == subtitle
                ? _value.subtitle
                : subtitle // ignore: cast_nullable_to_non_nullable
                    as String?,
        description:
            freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                    as String?,
        lectureRefs:
            null == lectureRefs
                ? _value._lectureRefs
                : lectureRefs // ignore: cast_nullable_to_non_nullable
                    as List<String>,
        navigationTags:
            null == navigationTags
                ? _value._navigationTags
                : navigationTags // ignore: cast_nullable_to_non_nullable
                    as List<ParentRef>,
        metaTagIds:
            null == metaTagIds
                ? _value._metaTagIds
                : metaTagIds // ignore: cast_nullable_to_non_nullable
                    as List<String>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$SeriesImpl implements _Series {
  const _$SeriesImpl({
    required this.id,
    required this.title,
    this.subtitle,
    this.description,
    final List<String> lectureRefs = const [],
    final List<ParentRef> navigationTags = const [],
    final List<String> metaTagIds = const [],
  }) : _lectureRefs = lectureRefs,
       _navigationTags = navigationTags,
       _metaTagIds = metaTagIds;

  factory _$SeriesImpl.fromJson(Map<String, dynamic> json) =>
      _$$SeriesImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String? subtitle;
  @override
  final String? description;
  final List<String> _lectureRefs;
  @override
  @JsonKey()
  List<String> get lectureRefs {
    if (_lectureRefs is EqualUnmodifiableListView) return _lectureRefs;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_lectureRefs);
  }

  final List<ParentRef> _navigationTags;
  @override
  @JsonKey()
  List<ParentRef> get navigationTags {
    if (_navigationTags is EqualUnmodifiableListView) return _navigationTags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_navigationTags);
  }

  final List<String> _metaTagIds;
  @override
  @JsonKey()
  List<String> get metaTagIds {
    if (_metaTagIds is EqualUnmodifiableListView) return _metaTagIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_metaTagIds);
  }

  @override
  String toString() {
    return 'Series(id: $id, title: $title, subtitle: $subtitle, description: $description, lectureRefs: $lectureRefs, navigationTags: $navigationTags, metaTagIds: $metaTagIds)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SeriesImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.subtitle, subtitle) ||
                other.subtitle == subtitle) &&
            (identical(other.description, description) ||
                other.description == description) &&
            const DeepCollectionEquality().equals(
              other._lectureRefs,
              _lectureRefs,
            ) &&
            const DeepCollectionEquality().equals(
              other._navigationTags,
              _navigationTags,
            ) &&
            const DeepCollectionEquality().equals(
              other._metaTagIds,
              _metaTagIds,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    subtitle,
    description,
    const DeepCollectionEquality().hash(_lectureRefs),
    const DeepCollectionEquality().hash(_navigationTags),
    const DeepCollectionEquality().hash(_metaTagIds),
  );

  /// Create a copy of Series
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SeriesImplCopyWith<_$SeriesImpl> get copyWith =>
      __$$SeriesImplCopyWithImpl<_$SeriesImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SeriesImplToJson(this);
  }
}

abstract class _Series implements Series {
  const factory _Series({
    required final String id,
    required final String title,
    final String? subtitle,
    final String? description,
    final List<String> lectureRefs,
    final List<ParentRef> navigationTags,
    final List<String> metaTagIds,
  }) = _$SeriesImpl;

  factory _Series.fromJson(Map<String, dynamic> json) = _$SeriesImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String? get subtitle;
  @override
  String? get description;
  @override
  List<String> get lectureRefs;
  @override
  List<ParentRef> get navigationTags;
  @override
  List<String> get metaTagIds;

  /// Create a copy of Series
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SeriesImplCopyWith<_$SeriesImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
