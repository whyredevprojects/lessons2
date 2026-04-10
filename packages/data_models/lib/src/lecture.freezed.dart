// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lecture.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Lecture _$LectureFromJson(Map<String, dynamic> json) {
  return _Lecture.fromJson(json);
}

/// @nodoc
mixin _$Lecture {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get subtitle => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  int get durationSeconds => throw _privateConstructorUsedError;
  List<MediaRepresentation> get representations =>
      throw _privateConstructorUsedError;
  List<Resource> get resources => throw _privateConstructorUsedError;
  List<ParentRef> get navigationTags => throw _privateConstructorUsedError;
  List<String> get metaTagIds => throw _privateConstructorUsedError;

  /// Serializes this Lecture to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Lecture
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LectureCopyWith<Lecture> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LectureCopyWith<$Res> {
  factory $LectureCopyWith(Lecture value, $Res Function(Lecture) then) =
      _$LectureCopyWithImpl<$Res, Lecture>;
  @useResult
  $Res call({
    String id,
    String title,
    String? subtitle,
    String? description,
    int durationSeconds,
    List<MediaRepresentation> representations,
    List<Resource> resources,
    List<ParentRef> navigationTags,
    List<String> metaTagIds,
  });
}

/// @nodoc
class _$LectureCopyWithImpl<$Res, $Val extends Lecture>
    implements $LectureCopyWith<$Res> {
  _$LectureCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Lecture
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? subtitle = freezed,
    Object? description = freezed,
    Object? durationSeconds = null,
    Object? representations = null,
    Object? resources = null,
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
            durationSeconds:
                null == durationSeconds
                    ? _value.durationSeconds
                    : durationSeconds // ignore: cast_nullable_to_non_nullable
                        as int,
            representations:
                null == representations
                    ? _value.representations
                    : representations // ignore: cast_nullable_to_non_nullable
                        as List<MediaRepresentation>,
            resources:
                null == resources
                    ? _value.resources
                    : resources // ignore: cast_nullable_to_non_nullable
                        as List<Resource>,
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
abstract class _$$LectureImplCopyWith<$Res> implements $LectureCopyWith<$Res> {
  factory _$$LectureImplCopyWith(
    _$LectureImpl value,
    $Res Function(_$LectureImpl) then,
  ) = __$$LectureImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String? subtitle,
    String? description,
    int durationSeconds,
    List<MediaRepresentation> representations,
    List<Resource> resources,
    List<ParentRef> navigationTags,
    List<String> metaTagIds,
  });
}

/// @nodoc
class __$$LectureImplCopyWithImpl<$Res>
    extends _$LectureCopyWithImpl<$Res, _$LectureImpl>
    implements _$$LectureImplCopyWith<$Res> {
  __$$LectureImplCopyWithImpl(
    _$LectureImpl _value,
    $Res Function(_$LectureImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Lecture
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? subtitle = freezed,
    Object? description = freezed,
    Object? durationSeconds = null,
    Object? representations = null,
    Object? resources = null,
    Object? navigationTags = null,
    Object? metaTagIds = null,
  }) {
    return _then(
      _$LectureImpl(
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
        durationSeconds:
            null == durationSeconds
                ? _value.durationSeconds
                : durationSeconds // ignore: cast_nullable_to_non_nullable
                    as int,
        representations:
            null == representations
                ? _value._representations
                : representations // ignore: cast_nullable_to_non_nullable
                    as List<MediaRepresentation>,
        resources:
            null == resources
                ? _value._resources
                : resources // ignore: cast_nullable_to_non_nullable
                    as List<Resource>,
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
class _$LectureImpl implements _Lecture {
  const _$LectureImpl({
    required this.id,
    required this.title,
    this.subtitle,
    this.description,
    required this.durationSeconds,
    final List<MediaRepresentation> representations = const [],
    final List<Resource> resources = const [],
    final List<ParentRef> navigationTags = const [],
    final List<String> metaTagIds = const [],
  }) : _representations = representations,
       _resources = resources,
       _navigationTags = navigationTags,
       _metaTagIds = metaTagIds;

  factory _$LectureImpl.fromJson(Map<String, dynamic> json) =>
      _$$LectureImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String? subtitle;
  @override
  final String? description;
  @override
  final int durationSeconds;
  final List<MediaRepresentation> _representations;
  @override
  @JsonKey()
  List<MediaRepresentation> get representations {
    if (_representations is EqualUnmodifiableListView) return _representations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_representations);
  }

  final List<Resource> _resources;
  @override
  @JsonKey()
  List<Resource> get resources {
    if (_resources is EqualUnmodifiableListView) return _resources;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_resources);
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
    return 'Lecture(id: $id, title: $title, subtitle: $subtitle, description: $description, durationSeconds: $durationSeconds, representations: $representations, resources: $resources, navigationTags: $navigationTags, metaTagIds: $metaTagIds)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LectureImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.subtitle, subtitle) ||
                other.subtitle == subtitle) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
            const DeepCollectionEquality().equals(
              other._representations,
              _representations,
            ) &&
            const DeepCollectionEquality().equals(
              other._resources,
              _resources,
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
    durationSeconds,
    const DeepCollectionEquality().hash(_representations),
    const DeepCollectionEquality().hash(_resources),
    const DeepCollectionEquality().hash(_navigationTags),
    const DeepCollectionEquality().hash(_metaTagIds),
  );

  /// Create a copy of Lecture
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LectureImplCopyWith<_$LectureImpl> get copyWith =>
      __$$LectureImplCopyWithImpl<_$LectureImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LectureImplToJson(this);
  }
}

abstract class _Lecture implements Lecture {
  const factory _Lecture({
    required final String id,
    required final String title,
    final String? subtitle,
    final String? description,
    required final int durationSeconds,
    final List<MediaRepresentation> representations,
    final List<Resource> resources,
    final List<ParentRef> navigationTags,
    final List<String> metaTagIds,
  }) = _$LectureImpl;

  factory _Lecture.fromJson(Map<String, dynamic> json) = _$LectureImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String? get subtitle;
  @override
  String? get description;
  @override
  int get durationSeconds;
  @override
  List<MediaRepresentation> get representations;
  @override
  List<Resource> get resources;
  @override
  List<ParentRef> get navigationTags;
  @override
  List<String> get metaTagIds;

  /// Create a copy of Lecture
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LectureImplCopyWith<_$LectureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
