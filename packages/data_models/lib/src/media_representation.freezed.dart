// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'media_representation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

MediaRepresentation _$MediaRepresentationFromJson(Map<String, dynamic> json) {
  return _MediaRepresentation.fromJson(json);
}

/// @nodoc
mixin _$MediaRepresentation {
  String get id => throw _privateConstructorUsedError;
  String get url => throw _privateConstructorUsedError;
  String get type => throw _privateConstructorUsedError;
  String? get codec => throw _privateConstructorUsedError;
  String? get qualityLabel => throw _privateConstructorUsedError;
  int? get fileSizeBytes => throw _privateConstructorUsedError;

  /// Serializes this MediaRepresentation to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MediaRepresentation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MediaRepresentationCopyWith<MediaRepresentation> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MediaRepresentationCopyWith<$Res> {
  factory $MediaRepresentationCopyWith(
    MediaRepresentation value,
    $Res Function(MediaRepresentation) then,
  ) = _$MediaRepresentationCopyWithImpl<$Res, MediaRepresentation>;
  @useResult
  $Res call({
    String id,
    String url,
    String type,
    String? codec,
    String? qualityLabel,
    int? fileSizeBytes,
  });
}

/// @nodoc
class _$MediaRepresentationCopyWithImpl<$Res, $Val extends MediaRepresentation>
    implements $MediaRepresentationCopyWith<$Res> {
  _$MediaRepresentationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MediaRepresentation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? url = null,
    Object? type = null,
    Object? codec = freezed,
    Object? qualityLabel = freezed,
    Object? fileSizeBytes = freezed,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            url:
                null == url
                    ? _value.url
                    : url // ignore: cast_nullable_to_non_nullable
                        as String,
            type:
                null == type
                    ? _value.type
                    : type // ignore: cast_nullable_to_non_nullable
                        as String,
            codec:
                freezed == codec
                    ? _value.codec
                    : codec // ignore: cast_nullable_to_non_nullable
                        as String?,
            qualityLabel:
                freezed == qualityLabel
                    ? _value.qualityLabel
                    : qualityLabel // ignore: cast_nullable_to_non_nullable
                        as String?,
            fileSizeBytes:
                freezed == fileSizeBytes
                    ? _value.fileSizeBytes
                    : fileSizeBytes // ignore: cast_nullable_to_non_nullable
                        as int?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$MediaRepresentationImplCopyWith<$Res>
    implements $MediaRepresentationCopyWith<$Res> {
  factory _$$MediaRepresentationImplCopyWith(
    _$MediaRepresentationImpl value,
    $Res Function(_$MediaRepresentationImpl) then,
  ) = __$$MediaRepresentationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String url,
    String type,
    String? codec,
    String? qualityLabel,
    int? fileSizeBytes,
  });
}

/// @nodoc
class __$$MediaRepresentationImplCopyWithImpl<$Res>
    extends _$MediaRepresentationCopyWithImpl<$Res, _$MediaRepresentationImpl>
    implements _$$MediaRepresentationImplCopyWith<$Res> {
  __$$MediaRepresentationImplCopyWithImpl(
    _$MediaRepresentationImpl _value,
    $Res Function(_$MediaRepresentationImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of MediaRepresentation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? url = null,
    Object? type = null,
    Object? codec = freezed,
    Object? qualityLabel = freezed,
    Object? fileSizeBytes = freezed,
  }) {
    return _then(
      _$MediaRepresentationImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        url:
            null == url
                ? _value.url
                : url // ignore: cast_nullable_to_non_nullable
                    as String,
        type:
            null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                    as String,
        codec:
            freezed == codec
                ? _value.codec
                : codec // ignore: cast_nullable_to_non_nullable
                    as String?,
        qualityLabel:
            freezed == qualityLabel
                ? _value.qualityLabel
                : qualityLabel // ignore: cast_nullable_to_non_nullable
                    as String?,
        fileSizeBytes:
            freezed == fileSizeBytes
                ? _value.fileSizeBytes
                : fileSizeBytes // ignore: cast_nullable_to_non_nullable
                    as int?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$MediaRepresentationImpl implements _MediaRepresentation {
  const _$MediaRepresentationImpl({
    required this.id,
    required this.url,
    required this.type,
    this.codec,
    this.qualityLabel,
    this.fileSizeBytes,
  });

  factory _$MediaRepresentationImpl.fromJson(Map<String, dynamic> json) =>
      _$$MediaRepresentationImplFromJson(json);

  @override
  final String id;
  @override
  final String url;
  @override
  final String type;
  @override
  final String? codec;
  @override
  final String? qualityLabel;
  @override
  final int? fileSizeBytes;

  @override
  String toString() {
    return 'MediaRepresentation(id: $id, url: $url, type: $type, codec: $codec, qualityLabel: $qualityLabel, fileSizeBytes: $fileSizeBytes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MediaRepresentationImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.codec, codec) || other.codec == codec) &&
            (identical(other.qualityLabel, qualityLabel) ||
                other.qualityLabel == qualityLabel) &&
            (identical(other.fileSizeBytes, fileSizeBytes) ||
                other.fileSizeBytes == fileSizeBytes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    url,
    type,
    codec,
    qualityLabel,
    fileSizeBytes,
  );

  /// Create a copy of MediaRepresentation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MediaRepresentationImplCopyWith<_$MediaRepresentationImpl> get copyWith =>
      __$$MediaRepresentationImplCopyWithImpl<_$MediaRepresentationImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$MediaRepresentationImplToJson(this);
  }
}

abstract class _MediaRepresentation implements MediaRepresentation {
  const factory _MediaRepresentation({
    required final String id,
    required final String url,
    required final String type,
    final String? codec,
    final String? qualityLabel,
    final int? fileSizeBytes,
  }) = _$MediaRepresentationImpl;

  factory _MediaRepresentation.fromJson(Map<String, dynamic> json) =
      _$MediaRepresentationImpl.fromJson;

  @override
  String get id;
  @override
  String get url;
  @override
  String get type;
  @override
  String? get codec;
  @override
  String? get qualityLabel;
  @override
  int? get fileSizeBytes;

  /// Create a copy of MediaRepresentation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MediaRepresentationImplCopyWith<_$MediaRepresentationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
