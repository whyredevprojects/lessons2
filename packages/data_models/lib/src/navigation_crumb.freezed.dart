// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'navigation_crumb.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$NavigationCrumb {
  String get title => throw _privateConstructorUsedError;
  NavigationChild get target => throw _privateConstructorUsedError;

  /// Create a copy of NavigationCrumb
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NavigationCrumbCopyWith<NavigationCrumb> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NavigationCrumbCopyWith<$Res> {
  factory $NavigationCrumbCopyWith(
    NavigationCrumb value,
    $Res Function(NavigationCrumb) then,
  ) = _$NavigationCrumbCopyWithImpl<$Res, NavigationCrumb>;
  @useResult
  $Res call({String title, NavigationChild target});

  $NavigationChildCopyWith<$Res> get target;
}

/// @nodoc
class _$NavigationCrumbCopyWithImpl<$Res, $Val extends NavigationCrumb>
    implements $NavigationCrumbCopyWith<$Res> {
  _$NavigationCrumbCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NavigationCrumb
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? title = null, Object? target = null}) {
    return _then(
      _value.copyWith(
            title:
                null == title
                    ? _value.title
                    : title // ignore: cast_nullable_to_non_nullable
                        as String,
            target:
                null == target
                    ? _value.target
                    : target // ignore: cast_nullable_to_non_nullable
                        as NavigationChild,
          )
          as $Val,
    );
  }

  /// Create a copy of NavigationCrumb
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $NavigationChildCopyWith<$Res> get target {
    return $NavigationChildCopyWith<$Res>(_value.target, (value) {
      return _then(_value.copyWith(target: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$NavigationCrumbImplCopyWith<$Res>
    implements $NavigationCrumbCopyWith<$Res> {
  factory _$$NavigationCrumbImplCopyWith(
    _$NavigationCrumbImpl value,
    $Res Function(_$NavigationCrumbImpl) then,
  ) = __$$NavigationCrumbImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String title, NavigationChild target});

  @override
  $NavigationChildCopyWith<$Res> get target;
}

/// @nodoc
class __$$NavigationCrumbImplCopyWithImpl<$Res>
    extends _$NavigationCrumbCopyWithImpl<$Res, _$NavigationCrumbImpl>
    implements _$$NavigationCrumbImplCopyWith<$Res> {
  __$$NavigationCrumbImplCopyWithImpl(
    _$NavigationCrumbImpl _value,
    $Res Function(_$NavigationCrumbImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NavigationCrumb
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? title = null, Object? target = null}) {
    return _then(
      _$NavigationCrumbImpl(
        title:
            null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                    as String,
        target:
            null == target
                ? _value.target
                : target // ignore: cast_nullable_to_non_nullable
                    as NavigationChild,
      ),
    );
  }
}

/// @nodoc

class _$NavigationCrumbImpl implements _NavigationCrumb {
  const _$NavigationCrumbImpl({required this.title, required this.target});

  @override
  final String title;
  @override
  final NavigationChild target;

  @override
  String toString() {
    return 'NavigationCrumb(title: $title, target: $target)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NavigationCrumbImpl &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.target, target) || other.target == target));
  }

  @override
  int get hashCode => Object.hash(runtimeType, title, target);

  /// Create a copy of NavigationCrumb
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NavigationCrumbImplCopyWith<_$NavigationCrumbImpl> get copyWith =>
      __$$NavigationCrumbImplCopyWithImpl<_$NavigationCrumbImpl>(
        this,
        _$identity,
      );
}

abstract class _NavigationCrumb implements NavigationCrumb {
  const factory _NavigationCrumb({
    required final String title,
    required final NavigationChild target,
  }) = _$NavigationCrumbImpl;

  @override
  String get title;
  @override
  NavigationChild get target;

  /// Create a copy of NavigationCrumb
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NavigationCrumbImplCopyWith<_$NavigationCrumbImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
