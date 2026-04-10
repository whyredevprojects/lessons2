// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'navigation_tag.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

NavigationTag _$NavigationTagFromJson(Map<String, dynamic> json) {
  return _NavigationTag.fromJson(json);
}

/// @nodoc
mixin _$NavigationTag {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get subtitle => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  List<ParentRef> get parentRefs => throw _privateConstructorUsedError;

  /// Serializes this NavigationTag to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of NavigationTag
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NavigationTagCopyWith<NavigationTag> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NavigationTagCopyWith<$Res> {
  factory $NavigationTagCopyWith(
    NavigationTag value,
    $Res Function(NavigationTag) then,
  ) = _$NavigationTagCopyWithImpl<$Res, NavigationTag>;
  @useResult
  $Res call({
    String id,
    String title,
    String? subtitle,
    String? description,
    List<ParentRef> parentRefs,
  });
}

/// @nodoc
class _$NavigationTagCopyWithImpl<$Res, $Val extends NavigationTag>
    implements $NavigationTagCopyWith<$Res> {
  _$NavigationTagCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NavigationTag
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? subtitle = freezed,
    Object? description = freezed,
    Object? parentRefs = null,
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
            parentRefs:
                null == parentRefs
                    ? _value.parentRefs
                    : parentRefs // ignore: cast_nullable_to_non_nullable
                        as List<ParentRef>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$NavigationTagImplCopyWith<$Res>
    implements $NavigationTagCopyWith<$Res> {
  factory _$$NavigationTagImplCopyWith(
    _$NavigationTagImpl value,
    $Res Function(_$NavigationTagImpl) then,
  ) = __$$NavigationTagImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String? subtitle,
    String? description,
    List<ParentRef> parentRefs,
  });
}

/// @nodoc
class __$$NavigationTagImplCopyWithImpl<$Res>
    extends _$NavigationTagCopyWithImpl<$Res, _$NavigationTagImpl>
    implements _$$NavigationTagImplCopyWith<$Res> {
  __$$NavigationTagImplCopyWithImpl(
    _$NavigationTagImpl _value,
    $Res Function(_$NavigationTagImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NavigationTag
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? subtitle = freezed,
    Object? description = freezed,
    Object? parentRefs = null,
  }) {
    return _then(
      _$NavigationTagImpl(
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
        parentRefs:
            null == parentRefs
                ? _value._parentRefs
                : parentRefs // ignore: cast_nullable_to_non_nullable
                    as List<ParentRef>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$NavigationTagImpl implements _NavigationTag {
  const _$NavigationTagImpl({
    required this.id,
    required this.title,
    this.subtitle,
    this.description,
    final List<ParentRef> parentRefs = const [],
  }) : _parentRefs = parentRefs;

  factory _$NavigationTagImpl.fromJson(Map<String, dynamic> json) =>
      _$$NavigationTagImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String? subtitle;
  @override
  final String? description;
  final List<ParentRef> _parentRefs;
  @override
  @JsonKey()
  List<ParentRef> get parentRefs {
    if (_parentRefs is EqualUnmodifiableListView) return _parentRefs;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_parentRefs);
  }

  @override
  String toString() {
    return 'NavigationTag(id: $id, title: $title, subtitle: $subtitle, description: $description, parentRefs: $parentRefs)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NavigationTagImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.subtitle, subtitle) ||
                other.subtitle == subtitle) &&
            (identical(other.description, description) ||
                other.description == description) &&
            const DeepCollectionEquality().equals(
              other._parentRefs,
              _parentRefs,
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
    const DeepCollectionEquality().hash(_parentRefs),
  );

  /// Create a copy of NavigationTag
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NavigationTagImplCopyWith<_$NavigationTagImpl> get copyWith =>
      __$$NavigationTagImplCopyWithImpl<_$NavigationTagImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NavigationTagImplToJson(this);
  }
}

abstract class _NavigationTag implements NavigationTag {
  const factory _NavigationTag({
    required final String id,
    required final String title,
    final String? subtitle,
    final String? description,
    final List<ParentRef> parentRefs,
  }) = _$NavigationTagImpl;

  factory _NavigationTag.fromJson(Map<String, dynamic> json) =
      _$NavigationTagImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String? get subtitle;
  @override
  String? get description;
  @override
  List<ParentRef> get parentRefs;

  /// Create a copy of NavigationTag
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NavigationTagImplCopyWith<_$NavigationTagImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
