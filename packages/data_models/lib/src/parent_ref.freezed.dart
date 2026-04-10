// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'parent_ref.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ParentRef _$ParentRefFromJson(Map<String, dynamic> json) {
  return _ParentRef.fromJson(json);
}

/// @nodoc
mixin _$ParentRef {
  String get parentId => throw _privateConstructorUsedError;
  int get displayOrder => throw _privateConstructorUsedError;

  /// Serializes this ParentRef to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ParentRef
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ParentRefCopyWith<ParentRef> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ParentRefCopyWith<$Res> {
  factory $ParentRefCopyWith(ParentRef value, $Res Function(ParentRef) then) =
      _$ParentRefCopyWithImpl<$Res, ParentRef>;
  @useResult
  $Res call({String parentId, int displayOrder});
}

/// @nodoc
class _$ParentRefCopyWithImpl<$Res, $Val extends ParentRef>
    implements $ParentRefCopyWith<$Res> {
  _$ParentRefCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ParentRef
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? parentId = null, Object? displayOrder = null}) {
    return _then(
      _value.copyWith(
            parentId:
                null == parentId
                    ? _value.parentId
                    : parentId // ignore: cast_nullable_to_non_nullable
                        as String,
            displayOrder:
                null == displayOrder
                    ? _value.displayOrder
                    : displayOrder // ignore: cast_nullable_to_non_nullable
                        as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ParentRefImplCopyWith<$Res>
    implements $ParentRefCopyWith<$Res> {
  factory _$$ParentRefImplCopyWith(
    _$ParentRefImpl value,
    $Res Function(_$ParentRefImpl) then,
  ) = __$$ParentRefImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String parentId, int displayOrder});
}

/// @nodoc
class __$$ParentRefImplCopyWithImpl<$Res>
    extends _$ParentRefCopyWithImpl<$Res, _$ParentRefImpl>
    implements _$$ParentRefImplCopyWith<$Res> {
  __$$ParentRefImplCopyWithImpl(
    _$ParentRefImpl _value,
    $Res Function(_$ParentRefImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ParentRef
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? parentId = null, Object? displayOrder = null}) {
    return _then(
      _$ParentRefImpl(
        parentId:
            null == parentId
                ? _value.parentId
                : parentId // ignore: cast_nullable_to_non_nullable
                    as String,
        displayOrder:
            null == displayOrder
                ? _value.displayOrder
                : displayOrder // ignore: cast_nullable_to_non_nullable
                    as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ParentRefImpl implements _ParentRef {
  const _$ParentRefImpl({required this.parentId, required this.displayOrder});

  factory _$ParentRefImpl.fromJson(Map<String, dynamic> json) =>
      _$$ParentRefImplFromJson(json);

  @override
  final String parentId;
  @override
  final int displayOrder;

  @override
  String toString() {
    return 'ParentRef(parentId: $parentId, displayOrder: $displayOrder)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ParentRefImpl &&
            (identical(other.parentId, parentId) ||
                other.parentId == parentId) &&
            (identical(other.displayOrder, displayOrder) ||
                other.displayOrder == displayOrder));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, parentId, displayOrder);

  /// Create a copy of ParentRef
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ParentRefImplCopyWith<_$ParentRefImpl> get copyWith =>
      __$$ParentRefImplCopyWithImpl<_$ParentRefImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ParentRefImplToJson(this);
  }
}

abstract class _ParentRef implements ParentRef {
  const factory _ParentRef({
    required final String parentId,
    required final int displayOrder,
  }) = _$ParentRefImpl;

  factory _ParentRef.fromJson(Map<String, dynamic> json) =
      _$ParentRefImpl.fromJson;

  @override
  String get parentId;
  @override
  int get displayOrder;

  /// Create a copy of ParentRef
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ParentRefImplCopyWith<_$ParentRefImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
