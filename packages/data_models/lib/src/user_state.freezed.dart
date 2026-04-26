// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FavoriteItem {

 String get targetKey; String get title; DateTime get savedAt; List<BreadcrumbRef> get breadcrumbs;
/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoriteItemCopyWith<FavoriteItem> get copyWith => _$FavoriteItemCopyWithImpl<FavoriteItem>(this as FavoriteItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteItem&&(identical(other.targetKey, targetKey) || other.targetKey == targetKey)&&(identical(other.title, title) || other.title == title)&&(identical(other.savedAt, savedAt) || other.savedAt == savedAt)&&const DeepCollectionEquality().equals(other.breadcrumbs, breadcrumbs));
}


@override
int get hashCode => Object.hash(runtimeType,targetKey,title,savedAt,const DeepCollectionEquality().hash(breadcrumbs));

@override
String toString() {
  return 'FavoriteItem(targetKey: $targetKey, title: $title, savedAt: $savedAt, breadcrumbs: $breadcrumbs)';
}


}

/// @nodoc
abstract mixin class $FavoriteItemCopyWith<$Res>  {
  factory $FavoriteItemCopyWith(FavoriteItem value, $Res Function(FavoriteItem) _then) = _$FavoriteItemCopyWithImpl;
@useResult
$Res call({
 String targetKey, String title, DateTime savedAt, List<BreadcrumbRef> breadcrumbs
});




}
/// @nodoc
class _$FavoriteItemCopyWithImpl<$Res>
    implements $FavoriteItemCopyWith<$Res> {
  _$FavoriteItemCopyWithImpl(this._self, this._then);

  final FavoriteItem _self;
  final $Res Function(FavoriteItem) _then;

/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? targetKey = null,Object? title = null,Object? savedAt = null,Object? breadcrumbs = null,}) {
  return _then(_self.copyWith(
targetKey: null == targetKey ? _self.targetKey : targetKey // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,breadcrumbs: null == breadcrumbs ? _self.breadcrumbs : breadcrumbs // ignore: cast_nullable_to_non_nullable
as List<BreadcrumbRef>,
  ));
}

}


/// Adds pattern-matching-related methods to [FavoriteItem].
extension FavoriteItemPatterns on FavoriteItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoriteItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoriteItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoriteItem value)  $default,){
final _that = this;
switch (_that) {
case _FavoriteItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoriteItem value)?  $default,){
final _that = this;
switch (_that) {
case _FavoriteItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String targetKey,  String title,  DateTime savedAt,  List<BreadcrumbRef> breadcrumbs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoriteItem() when $default != null:
return $default(_that.targetKey,_that.title,_that.savedAt,_that.breadcrumbs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String targetKey,  String title,  DateTime savedAt,  List<BreadcrumbRef> breadcrumbs)  $default,) {final _that = this;
switch (_that) {
case _FavoriteItem():
return $default(_that.targetKey,_that.title,_that.savedAt,_that.breadcrumbs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String targetKey,  String title,  DateTime savedAt,  List<BreadcrumbRef> breadcrumbs)?  $default,) {final _that = this;
switch (_that) {
case _FavoriteItem() when $default != null:
return $default(_that.targetKey,_that.title,_that.savedAt,_that.breadcrumbs);case _:
  return null;

}
}

}

/// @nodoc


class _FavoriteItem extends FavoriteItem {
  const _FavoriteItem({required this.targetKey, required this.title, required this.savedAt, final  List<BreadcrumbRef> breadcrumbs = const <BreadcrumbRef>[]}): _breadcrumbs = breadcrumbs,super._();
  

@override final  String targetKey;
@override final  String title;
@override final  DateTime savedAt;
 final  List<BreadcrumbRef> _breadcrumbs;
@override@JsonKey() List<BreadcrumbRef> get breadcrumbs {
  if (_breadcrumbs is EqualUnmodifiableListView) return _breadcrumbs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_breadcrumbs);
}


/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoriteItemCopyWith<_FavoriteItem> get copyWith => __$FavoriteItemCopyWithImpl<_FavoriteItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoriteItem&&(identical(other.targetKey, targetKey) || other.targetKey == targetKey)&&(identical(other.title, title) || other.title == title)&&(identical(other.savedAt, savedAt) || other.savedAt == savedAt)&&const DeepCollectionEquality().equals(other._breadcrumbs, _breadcrumbs));
}


@override
int get hashCode => Object.hash(runtimeType,targetKey,title,savedAt,const DeepCollectionEquality().hash(_breadcrumbs));

@override
String toString() {
  return 'FavoriteItem(targetKey: $targetKey, title: $title, savedAt: $savedAt, breadcrumbs: $breadcrumbs)';
}


}

/// @nodoc
abstract mixin class _$FavoriteItemCopyWith<$Res> implements $FavoriteItemCopyWith<$Res> {
  factory _$FavoriteItemCopyWith(_FavoriteItem value, $Res Function(_FavoriteItem) _then) = __$FavoriteItemCopyWithImpl;
@override @useResult
$Res call({
 String targetKey, String title, DateTime savedAt, List<BreadcrumbRef> breadcrumbs
});




}
/// @nodoc
class __$FavoriteItemCopyWithImpl<$Res>
    implements _$FavoriteItemCopyWith<$Res> {
  __$FavoriteItemCopyWithImpl(this._self, this._then);

  final _FavoriteItem _self;
  final $Res Function(_FavoriteItem) _then;

/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? targetKey = null,Object? title = null,Object? savedAt = null,Object? breadcrumbs = null,}) {
  return _then(_FavoriteItem(
targetKey: null == targetKey ? _self.targetKey : targetKey // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,breadcrumbs: null == breadcrumbs ? _self._breadcrumbs : breadcrumbs // ignore: cast_nullable_to_non_nullable
as List<BreadcrumbRef>,
  ));
}


}

/// @nodoc
mixin _$RecentItem {

 String get targetKey; String get title; DateTime get playedAt; List<BreadcrumbRef> get breadcrumbs;
/// Create a copy of RecentItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecentItemCopyWith<RecentItem> get copyWith => _$RecentItemCopyWithImpl<RecentItem>(this as RecentItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecentItem&&(identical(other.targetKey, targetKey) || other.targetKey == targetKey)&&(identical(other.title, title) || other.title == title)&&(identical(other.playedAt, playedAt) || other.playedAt == playedAt)&&const DeepCollectionEquality().equals(other.breadcrumbs, breadcrumbs));
}


@override
int get hashCode => Object.hash(runtimeType,targetKey,title,playedAt,const DeepCollectionEquality().hash(breadcrumbs));

@override
String toString() {
  return 'RecentItem(targetKey: $targetKey, title: $title, playedAt: $playedAt, breadcrumbs: $breadcrumbs)';
}


}

/// @nodoc
abstract mixin class $RecentItemCopyWith<$Res>  {
  factory $RecentItemCopyWith(RecentItem value, $Res Function(RecentItem) _then) = _$RecentItemCopyWithImpl;
@useResult
$Res call({
 String targetKey, String title, DateTime playedAt, List<BreadcrumbRef> breadcrumbs
});




}
/// @nodoc
class _$RecentItemCopyWithImpl<$Res>
    implements $RecentItemCopyWith<$Res> {
  _$RecentItemCopyWithImpl(this._self, this._then);

  final RecentItem _self;
  final $Res Function(RecentItem) _then;

/// Create a copy of RecentItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? targetKey = null,Object? title = null,Object? playedAt = null,Object? breadcrumbs = null,}) {
  return _then(_self.copyWith(
targetKey: null == targetKey ? _self.targetKey : targetKey // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,playedAt: null == playedAt ? _self.playedAt : playedAt // ignore: cast_nullable_to_non_nullable
as DateTime,breadcrumbs: null == breadcrumbs ? _self.breadcrumbs : breadcrumbs // ignore: cast_nullable_to_non_nullable
as List<BreadcrumbRef>,
  ));
}

}


/// Adds pattern-matching-related methods to [RecentItem].
extension RecentItemPatterns on RecentItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecentItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecentItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecentItem value)  $default,){
final _that = this;
switch (_that) {
case _RecentItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecentItem value)?  $default,){
final _that = this;
switch (_that) {
case _RecentItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String targetKey,  String title,  DateTime playedAt,  List<BreadcrumbRef> breadcrumbs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecentItem() when $default != null:
return $default(_that.targetKey,_that.title,_that.playedAt,_that.breadcrumbs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String targetKey,  String title,  DateTime playedAt,  List<BreadcrumbRef> breadcrumbs)  $default,) {final _that = this;
switch (_that) {
case _RecentItem():
return $default(_that.targetKey,_that.title,_that.playedAt,_that.breadcrumbs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String targetKey,  String title,  DateTime playedAt,  List<BreadcrumbRef> breadcrumbs)?  $default,) {final _that = this;
switch (_that) {
case _RecentItem() when $default != null:
return $default(_that.targetKey,_that.title,_that.playedAt,_that.breadcrumbs);case _:
  return null;

}
}

}

/// @nodoc


class _RecentItem extends RecentItem {
  const _RecentItem({required this.targetKey, required this.title, required this.playedAt, final  List<BreadcrumbRef> breadcrumbs = const <BreadcrumbRef>[]}): _breadcrumbs = breadcrumbs,super._();
  

@override final  String targetKey;
@override final  String title;
@override final  DateTime playedAt;
 final  List<BreadcrumbRef> _breadcrumbs;
@override@JsonKey() List<BreadcrumbRef> get breadcrumbs {
  if (_breadcrumbs is EqualUnmodifiableListView) return _breadcrumbs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_breadcrumbs);
}


/// Create a copy of RecentItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecentItemCopyWith<_RecentItem> get copyWith => __$RecentItemCopyWithImpl<_RecentItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecentItem&&(identical(other.targetKey, targetKey) || other.targetKey == targetKey)&&(identical(other.title, title) || other.title == title)&&(identical(other.playedAt, playedAt) || other.playedAt == playedAt)&&const DeepCollectionEquality().equals(other._breadcrumbs, _breadcrumbs));
}


@override
int get hashCode => Object.hash(runtimeType,targetKey,title,playedAt,const DeepCollectionEquality().hash(_breadcrumbs));

@override
String toString() {
  return 'RecentItem(targetKey: $targetKey, title: $title, playedAt: $playedAt, breadcrumbs: $breadcrumbs)';
}


}

/// @nodoc
abstract mixin class _$RecentItemCopyWith<$Res> implements $RecentItemCopyWith<$Res> {
  factory _$RecentItemCopyWith(_RecentItem value, $Res Function(_RecentItem) _then) = __$RecentItemCopyWithImpl;
@override @useResult
$Res call({
 String targetKey, String title, DateTime playedAt, List<BreadcrumbRef> breadcrumbs
});




}
/// @nodoc
class __$RecentItemCopyWithImpl<$Res>
    implements _$RecentItemCopyWith<$Res> {
  __$RecentItemCopyWithImpl(this._self, this._then);

  final _RecentItem _self;
  final $Res Function(_RecentItem) _then;

/// Create a copy of RecentItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? targetKey = null,Object? title = null,Object? playedAt = null,Object? breadcrumbs = null,}) {
  return _then(_RecentItem(
targetKey: null == targetKey ? _self.targetKey : targetKey // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,playedAt: null == playedAt ? _self.playedAt : playedAt // ignore: cast_nullable_to_non_nullable
as DateTime,breadcrumbs: null == breadcrumbs ? _self._breadcrumbs : breadcrumbs // ignore: cast_nullable_to_non_nullable
as List<BreadcrumbRef>,
  ));
}


}

/// @nodoc
mixin _$PlaybackPositionItem {

 String get lectureId; Duration get position; Duration? get duration; DateTime get updatedAt;
/// Create a copy of PlaybackPositionItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaybackPositionItemCopyWith<PlaybackPositionItem> get copyWith => _$PlaybackPositionItemCopyWithImpl<PlaybackPositionItem>(this as PlaybackPositionItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaybackPositionItem&&(identical(other.lectureId, lectureId) || other.lectureId == lectureId)&&(identical(other.position, position) || other.position == position)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode => Object.hash(runtimeType,lectureId,position,duration,updatedAt);

@override
String toString() {
  return 'PlaybackPositionItem(lectureId: $lectureId, position: $position, duration: $duration, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $PlaybackPositionItemCopyWith<$Res>  {
  factory $PlaybackPositionItemCopyWith(PlaybackPositionItem value, $Res Function(PlaybackPositionItem) _then) = _$PlaybackPositionItemCopyWithImpl;
@useResult
$Res call({
 String lectureId, Duration position, Duration? duration, DateTime updatedAt
});




}
/// @nodoc
class _$PlaybackPositionItemCopyWithImpl<$Res>
    implements $PlaybackPositionItemCopyWith<$Res> {
  _$PlaybackPositionItemCopyWithImpl(this._self, this._then);

  final PlaybackPositionItem _self;
  final $Res Function(PlaybackPositionItem) _then;

/// Create a copy of PlaybackPositionItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lectureId = null,Object? position = null,Object? duration = freezed,Object? updatedAt = null,}) {
  return _then(_self.copyWith(
lectureId: null == lectureId ? _self.lectureId : lectureId // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Duration,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PlaybackPositionItem].
extension PlaybackPositionItemPatterns on PlaybackPositionItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaybackPositionItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaybackPositionItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaybackPositionItem value)  $default,){
final _that = this;
switch (_that) {
case _PlaybackPositionItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaybackPositionItem value)?  $default,){
final _that = this;
switch (_that) {
case _PlaybackPositionItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String lectureId,  Duration position,  Duration? duration,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaybackPositionItem() when $default != null:
return $default(_that.lectureId,_that.position,_that.duration,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String lectureId,  Duration position,  Duration? duration,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _PlaybackPositionItem():
return $default(_that.lectureId,_that.position,_that.duration,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String lectureId,  Duration position,  Duration? duration,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _PlaybackPositionItem() when $default != null:
return $default(_that.lectureId,_that.position,_that.duration,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _PlaybackPositionItem extends PlaybackPositionItem {
  const _PlaybackPositionItem({required this.lectureId, required this.position, this.duration, required this.updatedAt}): super._();
  

@override final  String lectureId;
@override final  Duration position;
@override final  Duration? duration;
@override final  DateTime updatedAt;

/// Create a copy of PlaybackPositionItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaybackPositionItemCopyWith<_PlaybackPositionItem> get copyWith => __$PlaybackPositionItemCopyWithImpl<_PlaybackPositionItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaybackPositionItem&&(identical(other.lectureId, lectureId) || other.lectureId == lectureId)&&(identical(other.position, position) || other.position == position)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode => Object.hash(runtimeType,lectureId,position,duration,updatedAt);

@override
String toString() {
  return 'PlaybackPositionItem(lectureId: $lectureId, position: $position, duration: $duration, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$PlaybackPositionItemCopyWith<$Res> implements $PlaybackPositionItemCopyWith<$Res> {
  factory _$PlaybackPositionItemCopyWith(_PlaybackPositionItem value, $Res Function(_PlaybackPositionItem) _then) = __$PlaybackPositionItemCopyWithImpl;
@override @useResult
$Res call({
 String lectureId, Duration position, Duration? duration, DateTime updatedAt
});




}
/// @nodoc
class __$PlaybackPositionItemCopyWithImpl<$Res>
    implements _$PlaybackPositionItemCopyWith<$Res> {
  __$PlaybackPositionItemCopyWithImpl(this._self, this._then);

  final _PlaybackPositionItem _self;
  final $Res Function(_PlaybackPositionItem) _then;

/// Create a copy of PlaybackPositionItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lectureId = null,Object? position = null,Object? duration = freezed,Object? updatedAt = null,}) {
  return _then(_PlaybackPositionItem(
lectureId: null == lectureId ? _self.lectureId : lectureId // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Duration,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
