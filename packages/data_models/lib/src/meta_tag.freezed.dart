// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meta_tag.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

MetaTag _$MetaTagFromJson(Map<String, dynamic> json) {
  return _MetaTag.fromJson(json);
}

/// @nodoc
mixin _$MetaTag {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get subtitle => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;

  /// Serializes this MetaTag to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MetaTag
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MetaTagCopyWith<MetaTag> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MetaTagCopyWith<$Res> {
  factory $MetaTagCopyWith(MetaTag value, $Res Function(MetaTag) then) =
      _$MetaTagCopyWithImpl<$Res, MetaTag>;
  @useResult
  $Res call({
    String id,
    String title,
    String? subtitle,
    String? description,
    String category,
  });
}

/// @nodoc
class _$MetaTagCopyWithImpl<$Res, $Val extends MetaTag>
    implements $MetaTagCopyWith<$Res> {
  _$MetaTagCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MetaTag
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? subtitle = freezed,
    Object? description = freezed,
    Object? category = null,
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
            category:
                null == category
                    ? _value.category
                    : category // ignore: cast_nullable_to_non_nullable
                        as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$MetaTagImplCopyWith<$Res> implements $MetaTagCopyWith<$Res> {
  factory _$$MetaTagImplCopyWith(
    _$MetaTagImpl value,
    $Res Function(_$MetaTagImpl) then,
  ) = __$$MetaTagImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String? subtitle,
    String? description,
    String category,
  });
}

/// @nodoc
class __$$MetaTagImplCopyWithImpl<$Res>
    extends _$MetaTagCopyWithImpl<$Res, _$MetaTagImpl>
    implements _$$MetaTagImplCopyWith<$Res> {
  __$$MetaTagImplCopyWithImpl(
    _$MetaTagImpl _value,
    $Res Function(_$MetaTagImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of MetaTag
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? subtitle = freezed,
    Object? description = freezed,
    Object? category = null,
  }) {
    return _then(
      _$MetaTagImpl(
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
        category:
            null == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                    as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$MetaTagImpl implements _MetaTag {
  const _$MetaTagImpl({
    required this.id,
    required this.title,
    this.subtitle,
    this.description,
    required this.category,
  });

  factory _$MetaTagImpl.fromJson(Map<String, dynamic> json) =>
      _$$MetaTagImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String? subtitle;
  @override
  final String? description;
  @override
  final String category;

  @override
  String toString() {
    return 'MetaTag(id: $id, title: $title, subtitle: $subtitle, description: $description, category: $category)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MetaTagImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.subtitle, subtitle) ||
                other.subtitle == subtitle) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.category, category) ||
                other.category == category));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, title, subtitle, description, category);

  /// Create a copy of MetaTag
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MetaTagImplCopyWith<_$MetaTagImpl> get copyWith =>
      __$$MetaTagImplCopyWithImpl<_$MetaTagImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MetaTagImplToJson(this);
  }
}

abstract class _MetaTag implements MetaTag {
  const factory _MetaTag({
    required final String id,
    required final String title,
    final String? subtitle,
    final String? description,
    required final String category,
  }) = _$MetaTagImpl;

  factory _MetaTag.fromJson(Map<String, dynamic> json) = _$MetaTagImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String? get subtitle;
  @override
  String? get description;
  @override
  String get category;

  /// Create a copy of MetaTag
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MetaTagImplCopyWith<_$MetaTagImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
