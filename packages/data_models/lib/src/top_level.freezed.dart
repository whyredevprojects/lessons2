// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'top_level.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
TopLevelTarget _$TopLevelTargetFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'navigationTag':
          return NavigationTagTarget.fromJson(
            json
          );
                case 'metaTag':
          return MetaTagTarget.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'runtimeType',
  'TopLevelTarget',
  'Invalid union type "${json['runtimeType']}"!'
);
        }
      
}

/// @nodoc
mixin _$TopLevelTarget {

 String get tagId;
/// Create a copy of TopLevelTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TopLevelTargetCopyWith<TopLevelTarget> get copyWith => _$TopLevelTargetCopyWithImpl<TopLevelTarget>(this as TopLevelTarget, _$identity);

  /// Serializes this TopLevelTarget to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TopLevelTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TopLevelTarget&&(identical(other.tagId, _this.tagId) || other.tagId == _this.tagId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TopLevelTarget;
  return Object.hash(runtimeType,_this.tagId);
}

@override
String toString() {
  final _this = this as TopLevelTarget;
  return 'TopLevelTarget(tagId: ${_this.tagId})';
}


}

/// @nodoc
abstract mixin class $TopLevelTargetCopyWith<$Res>  {
  factory $TopLevelTargetCopyWith(TopLevelTarget value, $Res Function(TopLevelTarget) _then) = _$TopLevelTargetCopyWithImpl;
@useResult
$Res call({
 String tagId
});




}
/// @nodoc
class _$TopLevelTargetCopyWithImpl<$Res>
    implements $TopLevelTargetCopyWith<$Res> {
  _$TopLevelTargetCopyWithImpl(this._self, this._then);

  final TopLevelTarget _self;
  final $Res Function(TopLevelTarget) _then;

/// Create a copy of TopLevelTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tagId = null,}) {
  return _then(_self.copyWith(
tagId: null == tagId ? _self.tagId : tagId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TopLevelTarget].
extension TopLevelTargetPatterns on TopLevelTarget {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NavigationTagTarget value)?  navigationTag,TResult Function( MetaTagTarget value)?  metaTag,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NavigationTagTarget() when navigationTag != null:
return navigationTag(_that);case MetaTagTarget() when metaTag != null:
return metaTag(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NavigationTagTarget value)  navigationTag,required TResult Function( MetaTagTarget value)  metaTag,}){
final _that = this;
switch (_that) {
case NavigationTagTarget():
return navigationTag(_that);case MetaTagTarget():
return metaTag(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NavigationTagTarget value)?  navigationTag,TResult? Function( MetaTagTarget value)?  metaTag,}){
final _that = this;
switch (_that) {
case NavigationTagTarget() when navigationTag != null:
return navigationTag(_that);case MetaTagTarget() when metaTag != null:
return metaTag(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String tagId)?  navigationTag,TResult Function( String tagId)?  metaTag,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NavigationTagTarget() when navigationTag != null:
return navigationTag(_that.tagId);case MetaTagTarget() when metaTag != null:
return metaTag(_that.tagId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String tagId)  navigationTag,required TResult Function( String tagId)  metaTag,}) {final _that = this;
switch (_that) {
case NavigationTagTarget():
return navigationTag(_that.tagId);case MetaTagTarget():
return metaTag(_that.tagId);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String tagId)?  navigationTag,TResult? Function( String tagId)?  metaTag,}) {final _that = this;
switch (_that) {
case NavigationTagTarget() when navigationTag != null:
return navigationTag(_that.tagId);case MetaTagTarget() when metaTag != null:
return metaTag(_that.tagId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class NavigationTagTarget implements TopLevelTarget {
  const NavigationTagTarget(this.tagId, { String? $type}): $type = $type ?? 'navigationTag';
  factory NavigationTagTarget.fromJson(Map<String, dynamic> json) => _$NavigationTagTargetFromJson(json);

@override final  String tagId;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of TopLevelTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NavigationTagTargetCopyWith<NavigationTagTarget> get copyWith => _$NavigationTagTargetCopyWithImpl<NavigationTagTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NavigationTagTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationTagTarget&&(identical(other.tagId, tagId) || other.tagId == tagId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tagId);
}

@override
String toString() {
    return 'TopLevelTarget.navigationTag(tagId: $tagId)';
}


}

/// @nodoc
abstract mixin class $NavigationTagTargetCopyWith<$Res> implements $TopLevelTargetCopyWith<$Res> {
  factory $NavigationTagTargetCopyWith(NavigationTagTarget value, $Res Function(NavigationTagTarget) _then) = _$NavigationTagTargetCopyWithImpl;
@override @useResult
$Res call({
 String tagId
});




}
/// @nodoc
class _$NavigationTagTargetCopyWithImpl<$Res>
    implements $NavigationTagTargetCopyWith<$Res> {
  _$NavigationTagTargetCopyWithImpl(this._self, this._then);

  final NavigationTagTarget _self;
  final $Res Function(NavigationTagTarget) _then;

/// Create a copy of TopLevelTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tagId = null,}) {
  return _then(NavigationTagTarget(
null == tagId ? _self.tagId : tagId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable()

class MetaTagTarget implements TopLevelTarget {
  const MetaTagTarget(this.tagId, { String? $type}): $type = $type ?? 'metaTag';
  factory MetaTagTarget.fromJson(Map<String, dynamic> json) => _$MetaTagTargetFromJson(json);

@override final  String tagId;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of TopLevelTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MetaTagTargetCopyWith<MetaTagTarget> get copyWith => _$MetaTagTargetCopyWithImpl<MetaTagTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MetaTagTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MetaTagTarget&&(identical(other.tagId, tagId) || other.tagId == tagId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tagId);
}

@override
String toString() {
    return 'TopLevelTarget.metaTag(tagId: $tagId)';
}


}

/// @nodoc
abstract mixin class $MetaTagTargetCopyWith<$Res> implements $TopLevelTargetCopyWith<$Res> {
  factory $MetaTagTargetCopyWith(MetaTagTarget value, $Res Function(MetaTagTarget) _then) = _$MetaTagTargetCopyWithImpl;
@override @useResult
$Res call({
 String tagId
});




}
/// @nodoc
class _$MetaTagTargetCopyWithImpl<$Res>
    implements $MetaTagTargetCopyWith<$Res> {
  _$MetaTagTargetCopyWithImpl(this._self, this._then);

  final MetaTagTarget _self;
  final $Res Function(MetaTagTarget) _then;

/// Create a copy of TopLevelTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tagId = null,}) {
  return _then(MetaTagTarget(
null == tagId ? _self.tagId : tagId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TopLevelItem {

 String get id; String get title; String? get imageUrl; TopLevelTarget get target;/// Reachable, but not offered by default: the home list shows this tile
/// behind a "More" group. Literal, like the content models' own flag;
/// the tag a tile targets carries its own `extra` too, which is what
/// everything else (autoplay, progress, extra-content notices) reads.
 bool get extra;
/// Create a copy of TopLevelItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TopLevelItemCopyWith<TopLevelItem> get copyWith => _$TopLevelItemCopyWithImpl<TopLevelItem>(this as TopLevelItem, _$identity);

  /// Serializes this TopLevelItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TopLevelItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TopLevelItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.extra, _this.extra) || other.extra == _this.extra));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TopLevelItem;
  return Object.hash(runtimeType,_this.id,_this.title,_this.imageUrl,_this.target,_this.extra);
}

@override
String toString() {
  final _this = this as TopLevelItem;
  return 'TopLevelItem(id: ${_this.id}, title: ${_this.title}, imageUrl: ${_this.imageUrl}, target: ${_this.target}, extra: ${_this.extra})';
}


}

/// @nodoc
abstract mixin class $TopLevelItemCopyWith<$Res>  {
  factory $TopLevelItemCopyWith(TopLevelItem value, $Res Function(TopLevelItem) _then) = _$TopLevelItemCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? imageUrl, TopLevelTarget target, bool extra
});


$TopLevelTargetCopyWith<$Res> get target;

}
/// @nodoc
class _$TopLevelItemCopyWithImpl<$Res>
    implements $TopLevelItemCopyWith<$Res> {
  _$TopLevelItemCopyWithImpl(this._self, this._then);

  final TopLevelItem _self;
  final $Res Function(TopLevelItem) _then;

/// Create a copy of TopLevelItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? imageUrl = freezed,Object? target = null,Object? extra = null,}) {
  return _then(TopLevelItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as TopLevelTarget,extra: null == extra ? _self.extra : extra // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of TopLevelItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TopLevelTargetCopyWith<$Res> get target {
  
  return $TopLevelTargetCopyWith<$Res>(_self.target, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}


/// Adds pattern-matching-related methods to [TopLevelItem].
extension TopLevelItemPatterns on TopLevelItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TopLevelItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TopLevelItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TopLevelItem value)  $default,){
final _that = this;
switch (_that) {
case _TopLevelItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TopLevelItem value)?  $default,){
final _that = this;
switch (_that) {
case _TopLevelItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? imageUrl,  TopLevelTarget target,  bool extra)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TopLevelItem() when $default != null:
return $default(_that.id,_that.title,_that.imageUrl,_that.target,_that.extra);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? imageUrl,  TopLevelTarget target,  bool extra)  $default,) {final _that = this;
switch (_that) {
case _TopLevelItem():
return $default(_that.id,_that.title,_that.imageUrl,_that.target,_that.extra);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? imageUrl,  TopLevelTarget target,  bool extra)?  $default,) {final _that = this;
switch (_that) {
case _TopLevelItem() when $default != null:
return $default(_that.id,_that.title,_that.imageUrl,_that.target,_that.extra);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TopLevelItem implements TopLevelItem {
  const _TopLevelItem({required this.id, required this.title, this.imageUrl, required this.target, this.extra = false});
  factory _TopLevelItem.fromJson(Map<String, dynamic> json) => _$TopLevelItemFromJson(json);

@override final  String id;
@override final  String title;
@override final  String? imageUrl;
@override final  TopLevelTarget target;
/// Reachable, but not offered by default: the home list shows this tile
/// behind a "More" group. Literal, like the content models' own flag;
/// the tag a tile targets carries its own `extra` too, which is what
/// everything else (autoplay, progress, extra-content notices) reads.
@override@JsonKey() final  bool extra;

/// Create a copy of TopLevelItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TopLevelItemCopyWith<_TopLevelItem> get copyWith => __$TopLevelItemCopyWithImpl<_TopLevelItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TopLevelItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TopLevelItem&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.target, target) || other.target == target)&&(identical(other.extra, extra) || other.extra == extra));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,imageUrl,target,extra);
}

@override
String toString() {
    return 'TopLevelItem(id: $id, title: $title, imageUrl: $imageUrl, target: $target, extra: $extra)';
}


}

/// @nodoc
abstract mixin class _$TopLevelItemCopyWith<$Res> implements $TopLevelItemCopyWith<$Res> {
  factory _$TopLevelItemCopyWith(_TopLevelItem value, $Res Function(_TopLevelItem) _then) = __$TopLevelItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? imageUrl, TopLevelTarget target, bool extra
});


@override $TopLevelTargetCopyWith<$Res> get target;

}
/// @nodoc
class __$TopLevelItemCopyWithImpl<$Res>
    implements _$TopLevelItemCopyWith<$Res> {
  __$TopLevelItemCopyWithImpl(this._self, this._then);

  final _TopLevelItem _self;
  final $Res Function(_TopLevelItem) _then;

/// Create a copy of TopLevelItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? imageUrl = freezed,Object? target = null,Object? extra = null,}) {
  return _then(_TopLevelItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as TopLevelTarget,extra: null == extra ? _self.extra : extra // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of TopLevelItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TopLevelTargetCopyWith<$Res> get target {
  
  return $TopLevelTargetCopyWith<$Res>(_self.target, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}


/// @nodoc
mixin _$HomeData {

 String? get heroImageUrl;/// The home tiles of a catalog without [areas].
 List<TopLevelItem> get topLevelItems;/// The areas to choose from, each with its own tiles; empty for a
/// catalog that has none.
 List<ContentArea> get areas;
/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeDataCopyWith<HomeData> get copyWith => _$HomeDataCopyWithImpl<HomeData>(this as HomeData, _$identity);

  /// Serializes this HomeData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HomeData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeData&&(identical(other.heroImageUrl, _this.heroImageUrl) || other.heroImageUrl == _this.heroImageUrl)&&const DeepCollectionEquality().equals(other.topLevelItems, _this.topLevelItems)&&const DeepCollectionEquality().equals(other.areas, _this.areas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HomeData;
  return Object.hash(runtimeType,_this.heroImageUrl,const DeepCollectionEquality().hash(_this.topLevelItems),const DeepCollectionEquality().hash(_this.areas));
}

@override
String toString() {
  final _this = this as HomeData;
  return 'HomeData(heroImageUrl: ${_this.heroImageUrl}, topLevelItems: ${_this.topLevelItems}, areas: ${_this.areas})';
}


}

/// @nodoc
abstract mixin class $HomeDataCopyWith<$Res>  {
  factory $HomeDataCopyWith(HomeData value, $Res Function(HomeData) _then) = _$HomeDataCopyWithImpl;
@useResult
$Res call({
 String? heroImageUrl, List<TopLevelItem> topLevelItems, List<ContentArea> areas
});




}
/// @nodoc
class _$HomeDataCopyWithImpl<$Res>
    implements $HomeDataCopyWith<$Res> {
  _$HomeDataCopyWithImpl(this._self, this._then);

  final HomeData _self;
  final $Res Function(HomeData) _then;

/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? heroImageUrl = freezed,Object? topLevelItems = null,Object? areas = null,}) {
  return _then(HomeData(
heroImageUrl: freezed == heroImageUrl ? _self.heroImageUrl : heroImageUrl // ignore: cast_nullable_to_non_nullable
as String?,topLevelItems: null == topLevelItems ? _self.topLevelItems : topLevelItems // ignore: cast_nullable_to_non_nullable
as List<TopLevelItem>,areas: null == areas ? _self.areas : areas // ignore: cast_nullable_to_non_nullable
as List<ContentArea>,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeData].
extension HomeDataPatterns on HomeData {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeData() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeData value)  $default,){
final _that = this;
switch (_that) {
case _HomeData():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeData value)?  $default,){
final _that = this;
switch (_that) {
case _HomeData() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? heroImageUrl,  List<TopLevelItem> topLevelItems,  List<ContentArea> areas)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeData() when $default != null:
return $default(_that.heroImageUrl,_that.topLevelItems,_that.areas);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? heroImageUrl,  List<TopLevelItem> topLevelItems,  List<ContentArea> areas)  $default,) {final _that = this;
switch (_that) {
case _HomeData():
return $default(_that.heroImageUrl,_that.topLevelItems,_that.areas);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? heroImageUrl,  List<TopLevelItem> topLevelItems,  List<ContentArea> areas)?  $default,) {final _that = this;
switch (_that) {
case _HomeData() when $default != null:
return $default(_that.heroImageUrl,_that.topLevelItems,_that.areas);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HomeData implements HomeData {
  const _HomeData({this.heroImageUrl,  List<TopLevelItem> topLevelItems = const [],  List<ContentArea> areas = const []}): _topLevelItems = topLevelItems,_areas = areas;
  factory _HomeData.fromJson(Map<String, dynamic> json) => _$HomeDataFromJson(json);

@override final  String? heroImageUrl;
/// The home tiles of a catalog without [areas].
 final  List<TopLevelItem> _topLevelItems;
/// The home tiles of a catalog without [areas].
@override@JsonKey() List<TopLevelItem> get topLevelItems {
  if (_topLevelItems is EqualUnmodifiableListView) return _topLevelItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topLevelItems);
}

/// The areas to choose from, each with its own tiles; empty for a
/// catalog that has none.
 final  List<ContentArea> _areas;
/// The areas to choose from, each with its own tiles; empty for a
/// catalog that has none.
@override@JsonKey() List<ContentArea> get areas {
  if (_areas is EqualUnmodifiableListView) return _areas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_areas);
}


/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeDataCopyWith<_HomeData> get copyWith => __$HomeDataCopyWithImpl<_HomeData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeData&&(identical(other.heroImageUrl, heroImageUrl) || other.heroImageUrl == heroImageUrl)&&const DeepCollectionEquality().equals(other.topLevelItems, _topLevelItems)&&const DeepCollectionEquality().equals(other.areas, _areas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,heroImageUrl,const DeepCollectionEquality().hash(_topLevelItems),const DeepCollectionEquality().hash(_areas));
}

@override
String toString() {
    return 'HomeData(heroImageUrl: $heroImageUrl, topLevelItems: $topLevelItems, areas: $areas)';
}


}

/// @nodoc
abstract mixin class _$HomeDataCopyWith<$Res> implements $HomeDataCopyWith<$Res> {
  factory _$HomeDataCopyWith(_HomeData value, $Res Function(_HomeData) _then) = __$HomeDataCopyWithImpl;
@override @useResult
$Res call({
 String? heroImageUrl, List<TopLevelItem> topLevelItems, List<ContentArea> areas
});




}
/// @nodoc
class __$HomeDataCopyWithImpl<$Res>
    implements _$HomeDataCopyWith<$Res> {
  __$HomeDataCopyWithImpl(this._self, this._then);

  final _HomeData _self;
  final $Res Function(_HomeData) _then;

/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? heroImageUrl = freezed,Object? topLevelItems = null,Object? areas = null,}) {
  return _then(_HomeData(
heroImageUrl: freezed == heroImageUrl ? _self.heroImageUrl : heroImageUrl // ignore: cast_nullable_to_non_nullable
as String?,topLevelItems: null == topLevelItems ? _self._topLevelItems : topLevelItems // ignore: cast_nullable_to_non_nullable
as List<TopLevelItem>,areas: null == areas ? _self._areas : areas // ignore: cast_nullable_to_non_nullable
as List<ContentArea>,
  ));
}


}

// dart format on
