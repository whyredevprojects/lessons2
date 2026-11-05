// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FavoriteItem {

 String get targetKey; String get title; DateTime get savedAt;
/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoriteItemCopyWith<FavoriteItem> get copyWith => _$FavoriteItemCopyWithImpl<FavoriteItem>(this as FavoriteItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FavoriteItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteItem&&(identical(other.targetKey, _this.targetKey) || other.targetKey == _this.targetKey)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.savedAt, _this.savedAt) || other.savedAt == _this.savedAt));
}


@override
int get hashCode {
  final _this = this as FavoriteItem;
  return Object.hash(runtimeType,_this.targetKey,_this.title,_this.savedAt);
}

@override
String toString() {
  final _this = this as FavoriteItem;
  return 'FavoriteItem(targetKey: ${_this.targetKey}, title: ${_this.title}, savedAt: ${_this.savedAt})';
}


}

/// @nodoc
abstract mixin class $FavoriteItemCopyWith<$Res>  {
  factory $FavoriteItemCopyWith(FavoriteItem value, $Res Function(FavoriteItem) _then) = _$FavoriteItemCopyWithImpl;
@useResult
$Res call({
 String targetKey, String title, DateTime savedAt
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
@pragma('vm:prefer-inline') @override $Res call({Object? targetKey = null,Object? title = null,Object? savedAt = null,}) {
  return _then(FavoriteItem(
targetKey: null == targetKey ? _self.targetKey : targetKey // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String targetKey,  String title,  DateTime savedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoriteItem() when $default != null:
return $default(_that.targetKey,_that.title,_that.savedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String targetKey,  String title,  DateTime savedAt)  $default,) {final _that = this;
switch (_that) {
case _FavoriteItem():
return $default(_that.targetKey,_that.title,_that.savedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String targetKey,  String title,  DateTime savedAt)?  $default,) {final _that = this;
switch (_that) {
case _FavoriteItem() when $default != null:
return $default(_that.targetKey,_that.title,_that.savedAt);case _:
  return null;

}
}

}

/// @nodoc


class _FavoriteItem extends FavoriteItem {
  const _FavoriteItem({required this.targetKey, required this.title, required this.savedAt}): super._();
  

@override final  String targetKey;
@override final  String title;
@override final  DateTime savedAt;

/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoriteItemCopyWith<_FavoriteItem> get copyWith => __$FavoriteItemCopyWithImpl<_FavoriteItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoriteItem&&(identical(other.targetKey, targetKey) || other.targetKey == targetKey)&&(identical(other.title, title) || other.title == title)&&(identical(other.savedAt, savedAt) || other.savedAt == savedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,targetKey,title,savedAt);
}

@override
String toString() {
    return 'FavoriteItem(targetKey: $targetKey, title: $title, savedAt: $savedAt)';
}


}

/// @nodoc
abstract mixin class _$FavoriteItemCopyWith<$Res> implements $FavoriteItemCopyWith<$Res> {
  factory _$FavoriteItemCopyWith(_FavoriteItem value, $Res Function(_FavoriteItem) _then) = __$FavoriteItemCopyWithImpl;
@override @useResult
$Res call({
 String targetKey, String title, DateTime savedAt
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
@override @pragma('vm:prefer-inline') $Res call({Object? targetKey = null,Object? title = null,Object? savedAt = null,}) {
  return _then(_FavoriteItem(
targetKey: null == targetKey ? _self.targetKey : targetKey // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$RecentItem {

 String get targetKey; String get title; DateTime get playedAt;
/// Create a copy of RecentItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecentItemCopyWith<RecentItem> get copyWith => _$RecentItemCopyWithImpl<RecentItem>(this as RecentItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecentItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecentItem&&(identical(other.targetKey, _this.targetKey) || other.targetKey == _this.targetKey)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.playedAt, _this.playedAt) || other.playedAt == _this.playedAt));
}


@override
int get hashCode {
  final _this = this as RecentItem;
  return Object.hash(runtimeType,_this.targetKey,_this.title,_this.playedAt);
}

@override
String toString() {
  final _this = this as RecentItem;
  return 'RecentItem(targetKey: ${_this.targetKey}, title: ${_this.title}, playedAt: ${_this.playedAt})';
}


}

/// @nodoc
abstract mixin class $RecentItemCopyWith<$Res>  {
  factory $RecentItemCopyWith(RecentItem value, $Res Function(RecentItem) _then) = _$RecentItemCopyWithImpl;
@useResult
$Res call({
 String targetKey, String title, DateTime playedAt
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
@pragma('vm:prefer-inline') @override $Res call({Object? targetKey = null,Object? title = null,Object? playedAt = null,}) {
  return _then(RecentItem(
targetKey: null == targetKey ? _self.targetKey : targetKey // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,playedAt: null == playedAt ? _self.playedAt : playedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String targetKey,  String title,  DateTime playedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecentItem() when $default != null:
return $default(_that.targetKey,_that.title,_that.playedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String targetKey,  String title,  DateTime playedAt)  $default,) {final _that = this;
switch (_that) {
case _RecentItem():
return $default(_that.targetKey,_that.title,_that.playedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String targetKey,  String title,  DateTime playedAt)?  $default,) {final _that = this;
switch (_that) {
case _RecentItem() when $default != null:
return $default(_that.targetKey,_that.title,_that.playedAt);case _:
  return null;

}
}

}

/// @nodoc


class _RecentItem extends RecentItem {
  const _RecentItem({required this.targetKey, required this.title, required this.playedAt}): super._();
  

@override final  String targetKey;
@override final  String title;
@override final  DateTime playedAt;

/// Create a copy of RecentItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecentItemCopyWith<_RecentItem> get copyWith => __$RecentItemCopyWithImpl<_RecentItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecentItem&&(identical(other.targetKey, targetKey) || other.targetKey == targetKey)&&(identical(other.title, title) || other.title == title)&&(identical(other.playedAt, playedAt) || other.playedAt == playedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,targetKey,title,playedAt);
}

@override
String toString() {
    return 'RecentItem(targetKey: $targetKey, title: $title, playedAt: $playedAt)';
}


}

/// @nodoc
abstract mixin class _$RecentItemCopyWith<$Res> implements $RecentItemCopyWith<$Res> {
  factory _$RecentItemCopyWith(_RecentItem value, $Res Function(_RecentItem) _then) = __$RecentItemCopyWithImpl;
@override @useResult
$Res call({
 String targetKey, String title, DateTime playedAt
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
@override @pragma('vm:prefer-inline') $Res call({Object? targetKey = null,Object? title = null,Object? playedAt = null,}) {
  return _then(_RecentItem(
targetKey: null == targetKey ? _self.targetKey : targetKey // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,playedAt: null == playedAt ? _self.playedAt : playedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$PlaybackPositionItem {

 String get lectureId; Duration get position;/// The lecture's total length; [Duration.zero] when unknown. Records saved
/// while this field was nullable have no value and read back as zero.
 Duration get duration; DateTime get updatedAt;
/// Create a copy of PlaybackPositionItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaybackPositionItemCopyWith<PlaybackPositionItem> get copyWith => _$PlaybackPositionItemCopyWithImpl<PlaybackPositionItem>(this as PlaybackPositionItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaybackPositionItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaybackPositionItem&&(identical(other.lectureId, _this.lectureId) || other.lectureId == _this.lectureId)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as PlaybackPositionItem;
  return Object.hash(runtimeType,_this.lectureId,_this.position,_this.duration,_this.updatedAt);
}

@override
String toString() {
  final _this = this as PlaybackPositionItem;
  return 'PlaybackPositionItem(lectureId: ${_this.lectureId}, position: ${_this.position}, duration: ${_this.duration}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $PlaybackPositionItemCopyWith<$Res>  {
  factory $PlaybackPositionItemCopyWith(PlaybackPositionItem value, $Res Function(PlaybackPositionItem) _then) = _$PlaybackPositionItemCopyWithImpl;
@useResult
$Res call({
 String lectureId, Duration position, Duration duration, DateTime updatedAt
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
@pragma('vm:prefer-inline') @override $Res call({Object? lectureId = null,Object? position = null,Object? duration = null,Object? updatedAt = null,}) {
  return _then(PlaybackPositionItem(
lectureId: null == lectureId ? _self.lectureId : lectureId // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Duration,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String lectureId,  Duration position,  Duration duration,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String lectureId,  Duration position,  Duration duration,  DateTime updatedAt)  $default,) {final _that = this;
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String lectureId,  Duration position,  Duration duration,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _PlaybackPositionItem() when $default != null:
return $default(_that.lectureId,_that.position,_that.duration,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _PlaybackPositionItem extends PlaybackPositionItem {
  const _PlaybackPositionItem({required this.lectureId, required this.position, this.duration = Duration.zero, required this.updatedAt}): super._();
  

@override final  String lectureId;
@override final  Duration position;
/// The lecture's total length; [Duration.zero] when unknown. Records saved
/// while this field was nullable have no value and read back as zero.
@override@JsonKey() final  Duration duration;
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
int get hashCode {
    return Object.hash(runtimeType,lectureId,position,duration,updatedAt);
}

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
 String lectureId, Duration position, Duration duration, DateTime updatedAt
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
@override @pragma('vm:prefer-inline') $Res call({Object? lectureId = null,Object? position = null,Object? duration = null,Object? updatedAt = null,}) {
  return _then(_PlaybackPositionItem(
lectureId: null == lectureId ? _self.lectureId : lectureId // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Duration,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$CompletionItem {

 String get lectureId; DateTime get completedAt;/// The lecture's total length (seconds) at the time of completion — not seconds actually listened.
 int get durationSeconds;
/// Create a copy of CompletionItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompletionItemCopyWith<CompletionItem> get copyWith => _$CompletionItemCopyWithImpl<CompletionItem>(this as CompletionItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CompletionItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompletionItem&&(identical(other.lectureId, _this.lectureId) || other.lectureId == _this.lectureId)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.durationSeconds, _this.durationSeconds) || other.durationSeconds == _this.durationSeconds));
}


@override
int get hashCode {
  final _this = this as CompletionItem;
  return Object.hash(runtimeType,_this.lectureId,_this.completedAt,_this.durationSeconds);
}

@override
String toString() {
  final _this = this as CompletionItem;
  return 'CompletionItem(lectureId: ${_this.lectureId}, completedAt: ${_this.completedAt}, durationSeconds: ${_this.durationSeconds})';
}


}

/// @nodoc
abstract mixin class $CompletionItemCopyWith<$Res>  {
  factory $CompletionItemCopyWith(CompletionItem value, $Res Function(CompletionItem) _then) = _$CompletionItemCopyWithImpl;
@useResult
$Res call({
 String lectureId, DateTime completedAt, int durationSeconds
});




}
/// @nodoc
class _$CompletionItemCopyWithImpl<$Res>
    implements $CompletionItemCopyWith<$Res> {
  _$CompletionItemCopyWithImpl(this._self, this._then);

  final CompletionItem _self;
  final $Res Function(CompletionItem) _then;

/// Create a copy of CompletionItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lectureId = null,Object? completedAt = null,Object? durationSeconds = null,}) {
  return _then(CompletionItem(
lectureId: null == lectureId ? _self.lectureId : lectureId // ignore: cast_nullable_to_non_nullable
as String,completedAt: null == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CompletionItem].
extension CompletionItemPatterns on CompletionItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompletionItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompletionItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompletionItem value)  $default,){
final _that = this;
switch (_that) {
case _CompletionItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompletionItem value)?  $default,){
final _that = this;
switch (_that) {
case _CompletionItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String lectureId,  DateTime completedAt,  int durationSeconds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompletionItem() when $default != null:
return $default(_that.lectureId,_that.completedAt,_that.durationSeconds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String lectureId,  DateTime completedAt,  int durationSeconds)  $default,) {final _that = this;
switch (_that) {
case _CompletionItem():
return $default(_that.lectureId,_that.completedAt,_that.durationSeconds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String lectureId,  DateTime completedAt,  int durationSeconds)?  $default,) {final _that = this;
switch (_that) {
case _CompletionItem() when $default != null:
return $default(_that.lectureId,_that.completedAt,_that.durationSeconds);case _:
  return null;

}
}

}

/// @nodoc


class _CompletionItem implements CompletionItem {
  const _CompletionItem({required this.lectureId, required this.completedAt, this.durationSeconds = 0});
  

@override final  String lectureId;
@override final  DateTime completedAt;
/// The lecture's total length (seconds) at the time of completion — not seconds actually listened.
@override@JsonKey() final  int durationSeconds;

/// Create a copy of CompletionItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompletionItemCopyWith<_CompletionItem> get copyWith => __$CompletionItemCopyWithImpl<_CompletionItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompletionItem&&(identical(other.lectureId, lectureId) || other.lectureId == lectureId)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,lectureId,completedAt,durationSeconds);
}

@override
String toString() {
    return 'CompletionItem(lectureId: $lectureId, completedAt: $completedAt, durationSeconds: $durationSeconds)';
}


}

/// @nodoc
abstract mixin class _$CompletionItemCopyWith<$Res> implements $CompletionItemCopyWith<$Res> {
  factory _$CompletionItemCopyWith(_CompletionItem value, $Res Function(_CompletionItem) _then) = __$CompletionItemCopyWithImpl;
@override @useResult
$Res call({
 String lectureId, DateTime completedAt, int durationSeconds
});




}
/// @nodoc
class __$CompletionItemCopyWithImpl<$Res>
    implements _$CompletionItemCopyWith<$Res> {
  __$CompletionItemCopyWithImpl(this._self, this._then);

  final _CompletionItem _self;
  final $Res Function(_CompletionItem) _then;

/// Create a copy of CompletionItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lectureId = null,Object? completedAt = null,Object? durationSeconds = null,}) {
  return _then(_CompletionItem(
lectureId: null == lectureId ? _self.lectureId : lectureId // ignore: cast_nullable_to_non_nullable
as String,completedAt: null == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
