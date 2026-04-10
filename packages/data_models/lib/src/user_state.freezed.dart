// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$FavoriteItem {
  UserTarget get target => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  DateTime get savedAt => throw _privateConstructorUsedError;

  /// Create a copy of FavoriteItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FavoriteItemCopyWith<FavoriteItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FavoriteItemCopyWith<$Res> {
  factory $FavoriteItemCopyWith(
    FavoriteItem value,
    $Res Function(FavoriteItem) then,
  ) = _$FavoriteItemCopyWithImpl<$Res, FavoriteItem>;
  @useResult
  $Res call({UserTarget target, String title, DateTime savedAt});

  $UserTargetCopyWith<$Res> get target;
}

/// @nodoc
class _$FavoriteItemCopyWithImpl<$Res, $Val extends FavoriteItem>
    implements $FavoriteItemCopyWith<$Res> {
  _$FavoriteItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FavoriteItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? target = null,
    Object? title = null,
    Object? savedAt = null,
  }) {
    return _then(
      _value.copyWith(
            target:
                null == target
                    ? _value.target
                    : target // ignore: cast_nullable_to_non_nullable
                        as UserTarget,
            title:
                null == title
                    ? _value.title
                    : title // ignore: cast_nullable_to_non_nullable
                        as String,
            savedAt:
                null == savedAt
                    ? _value.savedAt
                    : savedAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
          )
          as $Val,
    );
  }

  /// Create a copy of FavoriteItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserTargetCopyWith<$Res> get target {
    return $UserTargetCopyWith<$Res>(_value.target, (value) {
      return _then(_value.copyWith(target: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$FavoriteItemImplCopyWith<$Res>
    implements $FavoriteItemCopyWith<$Res> {
  factory _$$FavoriteItemImplCopyWith(
    _$FavoriteItemImpl value,
    $Res Function(_$FavoriteItemImpl) then,
  ) = __$$FavoriteItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({UserTarget target, String title, DateTime savedAt});

  @override
  $UserTargetCopyWith<$Res> get target;
}

/// @nodoc
class __$$FavoriteItemImplCopyWithImpl<$Res>
    extends _$FavoriteItemCopyWithImpl<$Res, _$FavoriteItemImpl>
    implements _$$FavoriteItemImplCopyWith<$Res> {
  __$$FavoriteItemImplCopyWithImpl(
    _$FavoriteItemImpl _value,
    $Res Function(_$FavoriteItemImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FavoriteItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? target = null,
    Object? title = null,
    Object? savedAt = null,
  }) {
    return _then(
      _$FavoriteItemImpl(
        target:
            null == target
                ? _value.target
                : target // ignore: cast_nullable_to_non_nullable
                    as UserTarget,
        title:
            null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                    as String,
        savedAt:
            null == savedAt
                ? _value.savedAt
                : savedAt // ignore: cast_nullable_to_non_nullable
                    as DateTime,
      ),
    );
  }
}

/// @nodoc

class _$FavoriteItemImpl implements _FavoriteItem {
  const _$FavoriteItemImpl({
    required this.target,
    required this.title,
    required this.savedAt,
  });

  @override
  final UserTarget target;
  @override
  final String title;
  @override
  final DateTime savedAt;

  @override
  String toString() {
    return 'FavoriteItem(target: $target, title: $title, savedAt: $savedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FavoriteItemImpl &&
            (identical(other.target, target) || other.target == target) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.savedAt, savedAt) || other.savedAt == savedAt));
  }

  @override
  int get hashCode => Object.hash(runtimeType, target, title, savedAt);

  /// Create a copy of FavoriteItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FavoriteItemImplCopyWith<_$FavoriteItemImpl> get copyWith =>
      __$$FavoriteItemImplCopyWithImpl<_$FavoriteItemImpl>(this, _$identity);
}

abstract class _FavoriteItem implements FavoriteItem {
  const factory _FavoriteItem({
    required final UserTarget target,
    required final String title,
    required final DateTime savedAt,
  }) = _$FavoriteItemImpl;

  @override
  UserTarget get target;
  @override
  String get title;
  @override
  DateTime get savedAt;

  /// Create a copy of FavoriteItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FavoriteItemImplCopyWith<_$FavoriteItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$RecentItem {
  UserTarget get target => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  DateTime get playedAt => throw _privateConstructorUsedError;

  /// Create a copy of RecentItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecentItemCopyWith<RecentItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecentItemCopyWith<$Res> {
  factory $RecentItemCopyWith(
    RecentItem value,
    $Res Function(RecentItem) then,
  ) = _$RecentItemCopyWithImpl<$Res, RecentItem>;
  @useResult
  $Res call({UserTarget target, String title, DateTime playedAt});

  $UserTargetCopyWith<$Res> get target;
}

/// @nodoc
class _$RecentItemCopyWithImpl<$Res, $Val extends RecentItem>
    implements $RecentItemCopyWith<$Res> {
  _$RecentItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecentItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? target = null,
    Object? title = null,
    Object? playedAt = null,
  }) {
    return _then(
      _value.copyWith(
            target:
                null == target
                    ? _value.target
                    : target // ignore: cast_nullable_to_non_nullable
                        as UserTarget,
            title:
                null == title
                    ? _value.title
                    : title // ignore: cast_nullable_to_non_nullable
                        as String,
            playedAt:
                null == playedAt
                    ? _value.playedAt
                    : playedAt // ignore: cast_nullable_to_non_nullable
                        as DateTime,
          )
          as $Val,
    );
  }

  /// Create a copy of RecentItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserTargetCopyWith<$Res> get target {
    return $UserTargetCopyWith<$Res>(_value.target, (value) {
      return _then(_value.copyWith(target: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$RecentItemImplCopyWith<$Res>
    implements $RecentItemCopyWith<$Res> {
  factory _$$RecentItemImplCopyWith(
    _$RecentItemImpl value,
    $Res Function(_$RecentItemImpl) then,
  ) = __$$RecentItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({UserTarget target, String title, DateTime playedAt});

  @override
  $UserTargetCopyWith<$Res> get target;
}

/// @nodoc
class __$$RecentItemImplCopyWithImpl<$Res>
    extends _$RecentItemCopyWithImpl<$Res, _$RecentItemImpl>
    implements _$$RecentItemImplCopyWith<$Res> {
  __$$RecentItemImplCopyWithImpl(
    _$RecentItemImpl _value,
    $Res Function(_$RecentItemImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecentItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? target = null,
    Object? title = null,
    Object? playedAt = null,
  }) {
    return _then(
      _$RecentItemImpl(
        target:
            null == target
                ? _value.target
                : target // ignore: cast_nullable_to_non_nullable
                    as UserTarget,
        title:
            null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                    as String,
        playedAt:
            null == playedAt
                ? _value.playedAt
                : playedAt // ignore: cast_nullable_to_non_nullable
                    as DateTime,
      ),
    );
  }
}

/// @nodoc

class _$RecentItemImpl implements _RecentItem {
  const _$RecentItemImpl({
    required this.target,
    required this.title,
    required this.playedAt,
  });

  @override
  final UserTarget target;
  @override
  final String title;
  @override
  final DateTime playedAt;

  @override
  String toString() {
    return 'RecentItem(target: $target, title: $title, playedAt: $playedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecentItemImpl &&
            (identical(other.target, target) || other.target == target) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.playedAt, playedAt) ||
                other.playedAt == playedAt));
  }

  @override
  int get hashCode => Object.hash(runtimeType, target, title, playedAt);

  /// Create a copy of RecentItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecentItemImplCopyWith<_$RecentItemImpl> get copyWith =>
      __$$RecentItemImplCopyWithImpl<_$RecentItemImpl>(this, _$identity);
}

abstract class _RecentItem implements RecentItem {
  const factory _RecentItem({
    required final UserTarget target,
    required final String title,
    required final DateTime playedAt,
  }) = _$RecentItemImpl;

  @override
  UserTarget get target;
  @override
  String get title;
  @override
  DateTime get playedAt;

  /// Create a copy of RecentItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecentItemImplCopyWith<_$RecentItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
