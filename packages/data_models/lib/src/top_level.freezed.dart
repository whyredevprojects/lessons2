// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'top_level.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

TopLevelTarget _$TopLevelTargetFromJson(Map<String, dynamic> json) {
  switch (json['runtimeType']) {
    case 'navigationTag':
      return NavigationTagTarget.fromJson(json);
    case 'metaTag':
      return MetaTagTarget.fromJson(json);

    default:
      throw CheckedFromJsonException(
        json,
        'runtimeType',
        'TopLevelTarget',
        'Invalid union type "${json['runtimeType']}"!',
      );
  }
}

/// @nodoc
mixin _$TopLevelTarget {
  String get tagId => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String tagId) navigationTag,
    required TResult Function(String tagId) metaTag,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String tagId)? navigationTag,
    TResult? Function(String tagId)? metaTag,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String tagId)? navigationTag,
    TResult Function(String tagId)? metaTag,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NavigationTagTarget value) navigationTag,
    required TResult Function(MetaTagTarget value) metaTag,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NavigationTagTarget value)? navigationTag,
    TResult? Function(MetaTagTarget value)? metaTag,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NavigationTagTarget value)? navigationTag,
    TResult Function(MetaTagTarget value)? metaTag,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;

  /// Serializes this TopLevelTarget to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TopLevelTarget
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TopLevelTargetCopyWith<TopLevelTarget> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TopLevelTargetCopyWith<$Res> {
  factory $TopLevelTargetCopyWith(
    TopLevelTarget value,
    $Res Function(TopLevelTarget) then,
  ) = _$TopLevelTargetCopyWithImpl<$Res, TopLevelTarget>;
  @useResult
  $Res call({String tagId});
}

/// @nodoc
class _$TopLevelTargetCopyWithImpl<$Res, $Val extends TopLevelTarget>
    implements $TopLevelTargetCopyWith<$Res> {
  _$TopLevelTargetCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TopLevelTarget
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? tagId = null}) {
    return _then(
      _value.copyWith(
            tagId:
                null == tagId
                    ? _value.tagId
                    : tagId // ignore: cast_nullable_to_non_nullable
                        as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$NavigationTagTargetImplCopyWith<$Res>
    implements $TopLevelTargetCopyWith<$Res> {
  factory _$$NavigationTagTargetImplCopyWith(
    _$NavigationTagTargetImpl value,
    $Res Function(_$NavigationTagTargetImpl) then,
  ) = __$$NavigationTagTargetImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String tagId});
}

/// @nodoc
class __$$NavigationTagTargetImplCopyWithImpl<$Res>
    extends _$TopLevelTargetCopyWithImpl<$Res, _$NavigationTagTargetImpl>
    implements _$$NavigationTagTargetImplCopyWith<$Res> {
  __$$NavigationTagTargetImplCopyWithImpl(
    _$NavigationTagTargetImpl _value,
    $Res Function(_$NavigationTagTargetImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TopLevelTarget
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? tagId = null}) {
    return _then(
      _$NavigationTagTargetImpl(
        null == tagId
            ? _value.tagId
            : tagId // ignore: cast_nullable_to_non_nullable
                as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$NavigationTagTargetImpl implements NavigationTagTarget {
  const _$NavigationTagTargetImpl(this.tagId, {final String? $type})
    : $type = $type ?? 'navigationTag';

  factory _$NavigationTagTargetImpl.fromJson(Map<String, dynamic> json) =>
      _$$NavigationTagTargetImplFromJson(json);

  @override
  final String tagId;

  @JsonKey(name: 'runtimeType')
  final String $type;

  @override
  String toString() {
    return 'TopLevelTarget.navigationTag(tagId: $tagId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NavigationTagTargetImpl &&
            (identical(other.tagId, tagId) || other.tagId == tagId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, tagId);

  /// Create a copy of TopLevelTarget
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NavigationTagTargetImplCopyWith<_$NavigationTagTargetImpl> get copyWith =>
      __$$NavigationTagTargetImplCopyWithImpl<_$NavigationTagTargetImpl>(
        this,
        _$identity,
      );

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String tagId) navigationTag,
    required TResult Function(String tagId) metaTag,
  }) {
    return navigationTag(tagId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String tagId)? navigationTag,
    TResult? Function(String tagId)? metaTag,
  }) {
    return navigationTag?.call(tagId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String tagId)? navigationTag,
    TResult Function(String tagId)? metaTag,
    required TResult orElse(),
  }) {
    if (navigationTag != null) {
      return navigationTag(tagId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NavigationTagTarget value) navigationTag,
    required TResult Function(MetaTagTarget value) metaTag,
  }) {
    return navigationTag(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NavigationTagTarget value)? navigationTag,
    TResult? Function(MetaTagTarget value)? metaTag,
  }) {
    return navigationTag?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NavigationTagTarget value)? navigationTag,
    TResult Function(MetaTagTarget value)? metaTag,
    required TResult orElse(),
  }) {
    if (navigationTag != null) {
      return navigationTag(this);
    }
    return orElse();
  }

  @override
  Map<String, dynamic> toJson() {
    return _$$NavigationTagTargetImplToJson(this);
  }
}

abstract class NavigationTagTarget implements TopLevelTarget {
  const factory NavigationTagTarget(final String tagId) =
      _$NavigationTagTargetImpl;

  factory NavigationTagTarget.fromJson(Map<String, dynamic> json) =
      _$NavigationTagTargetImpl.fromJson;

  @override
  String get tagId;

  /// Create a copy of TopLevelTarget
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NavigationTagTargetImplCopyWith<_$NavigationTagTargetImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$MetaTagTargetImplCopyWith<$Res>
    implements $TopLevelTargetCopyWith<$Res> {
  factory _$$MetaTagTargetImplCopyWith(
    _$MetaTagTargetImpl value,
    $Res Function(_$MetaTagTargetImpl) then,
  ) = __$$MetaTagTargetImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String tagId});
}

/// @nodoc
class __$$MetaTagTargetImplCopyWithImpl<$Res>
    extends _$TopLevelTargetCopyWithImpl<$Res, _$MetaTagTargetImpl>
    implements _$$MetaTagTargetImplCopyWith<$Res> {
  __$$MetaTagTargetImplCopyWithImpl(
    _$MetaTagTargetImpl _value,
    $Res Function(_$MetaTagTargetImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TopLevelTarget
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? tagId = null}) {
    return _then(
      _$MetaTagTargetImpl(
        null == tagId
            ? _value.tagId
            : tagId // ignore: cast_nullable_to_non_nullable
                as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$MetaTagTargetImpl implements MetaTagTarget {
  const _$MetaTagTargetImpl(this.tagId, {final String? $type})
    : $type = $type ?? 'metaTag';

  factory _$MetaTagTargetImpl.fromJson(Map<String, dynamic> json) =>
      _$$MetaTagTargetImplFromJson(json);

  @override
  final String tagId;

  @JsonKey(name: 'runtimeType')
  final String $type;

  @override
  String toString() {
    return 'TopLevelTarget.metaTag(tagId: $tagId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MetaTagTargetImpl &&
            (identical(other.tagId, tagId) || other.tagId == tagId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, tagId);

  /// Create a copy of TopLevelTarget
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MetaTagTargetImplCopyWith<_$MetaTagTargetImpl> get copyWith =>
      __$$MetaTagTargetImplCopyWithImpl<_$MetaTagTargetImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String tagId) navigationTag,
    required TResult Function(String tagId) metaTag,
  }) {
    return metaTag(tagId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String tagId)? navigationTag,
    TResult? Function(String tagId)? metaTag,
  }) {
    return metaTag?.call(tagId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String tagId)? navigationTag,
    TResult Function(String tagId)? metaTag,
    required TResult orElse(),
  }) {
    if (metaTag != null) {
      return metaTag(tagId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NavigationTagTarget value) navigationTag,
    required TResult Function(MetaTagTarget value) metaTag,
  }) {
    return metaTag(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NavigationTagTarget value)? navigationTag,
    TResult? Function(MetaTagTarget value)? metaTag,
  }) {
    return metaTag?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NavigationTagTarget value)? navigationTag,
    TResult Function(MetaTagTarget value)? metaTag,
    required TResult orElse(),
  }) {
    if (metaTag != null) {
      return metaTag(this);
    }
    return orElse();
  }

  @override
  Map<String, dynamic> toJson() {
    return _$$MetaTagTargetImplToJson(this);
  }
}

abstract class MetaTagTarget implements TopLevelTarget {
  const factory MetaTagTarget(final String tagId) = _$MetaTagTargetImpl;

  factory MetaTagTarget.fromJson(Map<String, dynamic> json) =
      _$MetaTagTargetImpl.fromJson;

  @override
  String get tagId;

  /// Create a copy of TopLevelTarget
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MetaTagTargetImplCopyWith<_$MetaTagTargetImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TopLevelItem _$TopLevelItemFromJson(Map<String, dynamic> json) {
  return _TopLevelItem.fromJson(json);
}

/// @nodoc
mixin _$TopLevelItem {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get imageUrl => throw _privateConstructorUsedError;
  TopLevelTarget get target => throw _privateConstructorUsedError;

  /// Serializes this TopLevelItem to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TopLevelItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TopLevelItemCopyWith<TopLevelItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TopLevelItemCopyWith<$Res> {
  factory $TopLevelItemCopyWith(
    TopLevelItem value,
    $Res Function(TopLevelItem) then,
  ) = _$TopLevelItemCopyWithImpl<$Res, TopLevelItem>;
  @useResult
  $Res call({String id, String title, String? imageUrl, TopLevelTarget target});

  $TopLevelTargetCopyWith<$Res> get target;
}

/// @nodoc
class _$TopLevelItemCopyWithImpl<$Res, $Val extends TopLevelItem>
    implements $TopLevelItemCopyWith<$Res> {
  _$TopLevelItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TopLevelItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? imageUrl = freezed,
    Object? target = null,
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
            imageUrl:
                freezed == imageUrl
                    ? _value.imageUrl
                    : imageUrl // ignore: cast_nullable_to_non_nullable
                        as String?,
            target:
                null == target
                    ? _value.target
                    : target // ignore: cast_nullable_to_non_nullable
                        as TopLevelTarget,
          )
          as $Val,
    );
  }

  /// Create a copy of TopLevelItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TopLevelTargetCopyWith<$Res> get target {
    return $TopLevelTargetCopyWith<$Res>(_value.target, (value) {
      return _then(_value.copyWith(target: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$TopLevelItemImplCopyWith<$Res>
    implements $TopLevelItemCopyWith<$Res> {
  factory _$$TopLevelItemImplCopyWith(
    _$TopLevelItemImpl value,
    $Res Function(_$TopLevelItemImpl) then,
  ) = __$$TopLevelItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id, String title, String? imageUrl, TopLevelTarget target});

  @override
  $TopLevelTargetCopyWith<$Res> get target;
}

/// @nodoc
class __$$TopLevelItemImplCopyWithImpl<$Res>
    extends _$TopLevelItemCopyWithImpl<$Res, _$TopLevelItemImpl>
    implements _$$TopLevelItemImplCopyWith<$Res> {
  __$$TopLevelItemImplCopyWithImpl(
    _$TopLevelItemImpl _value,
    $Res Function(_$TopLevelItemImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TopLevelItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? imageUrl = freezed,
    Object? target = null,
  }) {
    return _then(
      _$TopLevelItemImpl(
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
        imageUrl:
            freezed == imageUrl
                ? _value.imageUrl
                : imageUrl // ignore: cast_nullable_to_non_nullable
                    as String?,
        target:
            null == target
                ? _value.target
                : target // ignore: cast_nullable_to_non_nullable
                    as TopLevelTarget,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TopLevelItemImpl implements _TopLevelItem {
  const _$TopLevelItemImpl({
    required this.id,
    required this.title,
    this.imageUrl,
    required this.target,
  });

  factory _$TopLevelItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$TopLevelItemImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String? imageUrl;
  @override
  final TopLevelTarget target;

  @override
  String toString() {
    return 'TopLevelItem(id: $id, title: $title, imageUrl: $imageUrl, target: $target)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TopLevelItemImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.target, target) || other.target == target));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, title, imageUrl, target);

  /// Create a copy of TopLevelItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TopLevelItemImplCopyWith<_$TopLevelItemImpl> get copyWith =>
      __$$TopLevelItemImplCopyWithImpl<_$TopLevelItemImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TopLevelItemImplToJson(this);
  }
}

abstract class _TopLevelItem implements TopLevelItem {
  const factory _TopLevelItem({
    required final String id,
    required final String title,
    final String? imageUrl,
    required final TopLevelTarget target,
  }) = _$TopLevelItemImpl;

  factory _TopLevelItem.fromJson(Map<String, dynamic> json) =
      _$TopLevelItemImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String? get imageUrl;
  @override
  TopLevelTarget get target;

  /// Create a copy of TopLevelItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TopLevelItemImplCopyWith<_$TopLevelItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

HomeData _$HomeDataFromJson(Map<String, dynamic> json) {
  return _HomeData.fromJson(json);
}

/// @nodoc
mixin _$HomeData {
  String? get heroImageUrl => throw _privateConstructorUsedError;
  List<TopLevelItem> get topLevelItems => throw _privateConstructorUsedError;

  /// Serializes this HomeData to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of HomeData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HomeDataCopyWith<HomeData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HomeDataCopyWith<$Res> {
  factory $HomeDataCopyWith(HomeData value, $Res Function(HomeData) then) =
      _$HomeDataCopyWithImpl<$Res, HomeData>;
  @useResult
  $Res call({String? heroImageUrl, List<TopLevelItem> topLevelItems});
}

/// @nodoc
class _$HomeDataCopyWithImpl<$Res, $Val extends HomeData>
    implements $HomeDataCopyWith<$Res> {
  _$HomeDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HomeData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? heroImageUrl = freezed, Object? topLevelItems = null}) {
    return _then(
      _value.copyWith(
            heroImageUrl:
                freezed == heroImageUrl
                    ? _value.heroImageUrl
                    : heroImageUrl // ignore: cast_nullable_to_non_nullable
                        as String?,
            topLevelItems:
                null == topLevelItems
                    ? _value.topLevelItems
                    : topLevelItems // ignore: cast_nullable_to_non_nullable
                        as List<TopLevelItem>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$HomeDataImplCopyWith<$Res>
    implements $HomeDataCopyWith<$Res> {
  factory _$$HomeDataImplCopyWith(
    _$HomeDataImpl value,
    $Res Function(_$HomeDataImpl) then,
  ) = __$$HomeDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String? heroImageUrl, List<TopLevelItem> topLevelItems});
}

/// @nodoc
class __$$HomeDataImplCopyWithImpl<$Res>
    extends _$HomeDataCopyWithImpl<$Res, _$HomeDataImpl>
    implements _$$HomeDataImplCopyWith<$Res> {
  __$$HomeDataImplCopyWithImpl(
    _$HomeDataImpl _value,
    $Res Function(_$HomeDataImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of HomeData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? heroImageUrl = freezed, Object? topLevelItems = null}) {
    return _then(
      _$HomeDataImpl(
        heroImageUrl:
            freezed == heroImageUrl
                ? _value.heroImageUrl
                : heroImageUrl // ignore: cast_nullable_to_non_nullable
                    as String?,
        topLevelItems:
            null == topLevelItems
                ? _value._topLevelItems
                : topLevelItems // ignore: cast_nullable_to_non_nullable
                    as List<TopLevelItem>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$HomeDataImpl implements _HomeData {
  const _$HomeDataImpl({
    this.heroImageUrl,
    final List<TopLevelItem> topLevelItems = const [],
  }) : _topLevelItems = topLevelItems;

  factory _$HomeDataImpl.fromJson(Map<String, dynamic> json) =>
      _$$HomeDataImplFromJson(json);

  @override
  final String? heroImageUrl;
  final List<TopLevelItem> _topLevelItems;
  @override
  @JsonKey()
  List<TopLevelItem> get topLevelItems {
    if (_topLevelItems is EqualUnmodifiableListView) return _topLevelItems;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_topLevelItems);
  }

  @override
  String toString() {
    return 'HomeData(heroImageUrl: $heroImageUrl, topLevelItems: $topLevelItems)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HomeDataImpl &&
            (identical(other.heroImageUrl, heroImageUrl) ||
                other.heroImageUrl == heroImageUrl) &&
            const DeepCollectionEquality().equals(
              other._topLevelItems,
              _topLevelItems,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    heroImageUrl,
    const DeepCollectionEquality().hash(_topLevelItems),
  );

  /// Create a copy of HomeData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HomeDataImplCopyWith<_$HomeDataImpl> get copyWith =>
      __$$HomeDataImplCopyWithImpl<_$HomeDataImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$HomeDataImplToJson(this);
  }
}

abstract class _HomeData implements HomeData {
  const factory _HomeData({
    final String? heroImageUrl,
    final List<TopLevelItem> topLevelItems,
  }) = _$HomeDataImpl;

  factory _HomeData.fromJson(Map<String, dynamic> json) =
      _$HomeDataImpl.fromJson;

  @override
  String? get heroImageUrl;
  @override
  List<TopLevelItem> get topLevelItems;

  /// Create a copy of HomeData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HomeDataImplCopyWith<_$HomeDataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
