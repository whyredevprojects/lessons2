// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'progress_types.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TagProgressStats {

 String get tagId; int get totalLectures; int get completedCount; double get percent; Duration get totalCompletedLength;
/// Create a copy of TagProgressStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TagProgressStatsCopyWith<TagProgressStats> get copyWith => _$TagProgressStatsCopyWithImpl<TagProgressStats>(this as TagProgressStats, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TagProgressStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TagProgressStats&&(identical(other.tagId, _this.tagId) || other.tagId == _this.tagId)&&(identical(other.totalLectures, _this.totalLectures) || other.totalLectures == _this.totalLectures)&&(identical(other.completedCount, _this.completedCount) || other.completedCount == _this.completedCount)&&(identical(other.percent, _this.percent) || other.percent == _this.percent)&&(identical(other.totalCompletedLength, _this.totalCompletedLength) || other.totalCompletedLength == _this.totalCompletedLength));
}


@override
int get hashCode {
  final _this = this as TagProgressStats;
  return Object.hash(runtimeType,_this.tagId,_this.totalLectures,_this.completedCount,_this.percent,_this.totalCompletedLength);
}

@override
String toString() {
  final _this = this as TagProgressStats;
  return 'TagProgressStats(tagId: ${_this.tagId}, totalLectures: ${_this.totalLectures}, completedCount: ${_this.completedCount}, percent: ${_this.percent}, totalCompletedLength: ${_this.totalCompletedLength})';
}


}

/// @nodoc
abstract mixin class $TagProgressStatsCopyWith<$Res>  {
  factory $TagProgressStatsCopyWith(TagProgressStats value, $Res Function(TagProgressStats) _then) = _$TagProgressStatsCopyWithImpl;
@useResult
$Res call({
 String tagId, int totalLectures, int completedCount, double percent, Duration totalCompletedLength
});




}
/// @nodoc
class _$TagProgressStatsCopyWithImpl<$Res>
    implements $TagProgressStatsCopyWith<$Res> {
  _$TagProgressStatsCopyWithImpl(this._self, this._then);

  final TagProgressStats _self;
  final $Res Function(TagProgressStats) _then;

/// Create a copy of TagProgressStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tagId = null,Object? totalLectures = null,Object? completedCount = null,Object? percent = null,Object? totalCompletedLength = null,}) {
  return _then(TagProgressStats(
tagId: null == tagId ? _self.tagId : tagId // ignore: cast_nullable_to_non_nullable
as String,totalLectures: null == totalLectures ? _self.totalLectures : totalLectures // ignore: cast_nullable_to_non_nullable
as int,completedCount: null == completedCount ? _self.completedCount : completedCount // ignore: cast_nullable_to_non_nullable
as int,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as double,totalCompletedLength: null == totalCompletedLength ? _self.totalCompletedLength : totalCompletedLength // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}

}


/// Adds pattern-matching-related methods to [TagProgressStats].
extension TagProgressStatsPatterns on TagProgressStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TagProgressStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TagProgressStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TagProgressStats value)  $default,){
final _that = this;
switch (_that) {
case _TagProgressStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TagProgressStats value)?  $default,){
final _that = this;
switch (_that) {
case _TagProgressStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tagId,  int totalLectures,  int completedCount,  double percent,  Duration totalCompletedLength)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TagProgressStats() when $default != null:
return $default(_that.tagId,_that.totalLectures,_that.completedCount,_that.percent,_that.totalCompletedLength);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tagId,  int totalLectures,  int completedCount,  double percent,  Duration totalCompletedLength)  $default,) {final _that = this;
switch (_that) {
case _TagProgressStats():
return $default(_that.tagId,_that.totalLectures,_that.completedCount,_that.percent,_that.totalCompletedLength);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tagId,  int totalLectures,  int completedCount,  double percent,  Duration totalCompletedLength)?  $default,) {final _that = this;
switch (_that) {
case _TagProgressStats() when $default != null:
return $default(_that.tagId,_that.totalLectures,_that.completedCount,_that.percent,_that.totalCompletedLength);case _:
  return null;

}
}

}

/// @nodoc


class _TagProgressStats implements TagProgressStats {
  const _TagProgressStats({required this.tagId, required this.totalLectures, required this.completedCount, required this.percent, required this.totalCompletedLength});
  

@override final  String tagId;
@override final  int totalLectures;
@override final  int completedCount;
@override final  double percent;
@override final  Duration totalCompletedLength;

/// Create a copy of TagProgressStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TagProgressStatsCopyWith<_TagProgressStats> get copyWith => __$TagProgressStatsCopyWithImpl<_TagProgressStats>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TagProgressStats&&(identical(other.tagId, tagId) || other.tagId == tagId)&&(identical(other.totalLectures, totalLectures) || other.totalLectures == totalLectures)&&(identical(other.completedCount, completedCount) || other.completedCount == completedCount)&&(identical(other.percent, percent) || other.percent == percent)&&(identical(other.totalCompletedLength, totalCompletedLength) || other.totalCompletedLength == totalCompletedLength));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tagId,totalLectures,completedCount,percent,totalCompletedLength);
}

@override
String toString() {
    return 'TagProgressStats(tagId: $tagId, totalLectures: $totalLectures, completedCount: $completedCount, percent: $percent, totalCompletedLength: $totalCompletedLength)';
}


}

/// @nodoc
abstract mixin class _$TagProgressStatsCopyWith<$Res> implements $TagProgressStatsCopyWith<$Res> {
  factory _$TagProgressStatsCopyWith(_TagProgressStats value, $Res Function(_TagProgressStats) _then) = __$TagProgressStatsCopyWithImpl;
@override @useResult
$Res call({
 String tagId, int totalLectures, int completedCount, double percent, Duration totalCompletedLength
});




}
/// @nodoc
class __$TagProgressStatsCopyWithImpl<$Res>
    implements _$TagProgressStatsCopyWith<$Res> {
  __$TagProgressStatsCopyWithImpl(this._self, this._then);

  final _TagProgressStats _self;
  final $Res Function(_TagProgressStats) _then;

/// Create a copy of TagProgressStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tagId = null,Object? totalLectures = null,Object? completedCount = null,Object? percent = null,Object? totalCompletedLength = null,}) {
  return _then(_TagProgressStats(
tagId: null == tagId ? _self.tagId : tagId // ignore: cast_nullable_to_non_nullable
as String,totalLectures: null == totalLectures ? _self.totalLectures : totalLectures // ignore: cast_nullable_to_non_nullable
as int,completedCount: null == completedCount ? _self.completedCount : completedCount // ignore: cast_nullable_to_non_nullable
as int,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as double,totalCompletedLength: null == totalCompletedLength ? _self.totalCompletedLength : totalCompletedLength // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

/// @nodoc
mixin _$ProgressSummary {

 int get totalCompleted; Duration get totalCompletedLength;
/// Create a copy of ProgressSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgressSummaryCopyWith<ProgressSummary> get copyWith => _$ProgressSummaryCopyWithImpl<ProgressSummary>(this as ProgressSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProgressSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProgressSummary&&(identical(other.totalCompleted, _this.totalCompleted) || other.totalCompleted == _this.totalCompleted)&&(identical(other.totalCompletedLength, _this.totalCompletedLength) || other.totalCompletedLength == _this.totalCompletedLength));
}


@override
int get hashCode {
  final _this = this as ProgressSummary;
  return Object.hash(runtimeType,_this.totalCompleted,_this.totalCompletedLength);
}

@override
String toString() {
  final _this = this as ProgressSummary;
  return 'ProgressSummary(totalCompleted: ${_this.totalCompleted}, totalCompletedLength: ${_this.totalCompletedLength})';
}


}

/// @nodoc
abstract mixin class $ProgressSummaryCopyWith<$Res>  {
  factory $ProgressSummaryCopyWith(ProgressSummary value, $Res Function(ProgressSummary) _then) = _$ProgressSummaryCopyWithImpl;
@useResult
$Res call({
 int totalCompleted, Duration totalCompletedLength
});




}
/// @nodoc
class _$ProgressSummaryCopyWithImpl<$Res>
    implements $ProgressSummaryCopyWith<$Res> {
  _$ProgressSummaryCopyWithImpl(this._self, this._then);

  final ProgressSummary _self;
  final $Res Function(ProgressSummary) _then;

/// Create a copy of ProgressSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalCompleted = null,Object? totalCompletedLength = null,}) {
  return _then(ProgressSummary(
totalCompleted: null == totalCompleted ? _self.totalCompleted : totalCompleted // ignore: cast_nullable_to_non_nullable
as int,totalCompletedLength: null == totalCompletedLength ? _self.totalCompletedLength : totalCompletedLength // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}

}


/// Adds pattern-matching-related methods to [ProgressSummary].
extension ProgressSummaryPatterns on ProgressSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProgressSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProgressSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProgressSummary value)  $default,){
final _that = this;
switch (_that) {
case _ProgressSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProgressSummary value)?  $default,){
final _that = this;
switch (_that) {
case _ProgressSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalCompleted,  Duration totalCompletedLength)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProgressSummary() when $default != null:
return $default(_that.totalCompleted,_that.totalCompletedLength);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalCompleted,  Duration totalCompletedLength)  $default,) {final _that = this;
switch (_that) {
case _ProgressSummary():
return $default(_that.totalCompleted,_that.totalCompletedLength);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalCompleted,  Duration totalCompletedLength)?  $default,) {final _that = this;
switch (_that) {
case _ProgressSummary() when $default != null:
return $default(_that.totalCompleted,_that.totalCompletedLength);case _:
  return null;

}
}

}

/// @nodoc


class _ProgressSummary implements ProgressSummary {
  const _ProgressSummary({required this.totalCompleted, required this.totalCompletedLength});
  

@override final  int totalCompleted;
@override final  Duration totalCompletedLength;

/// Create a copy of ProgressSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgressSummaryCopyWith<_ProgressSummary> get copyWith => __$ProgressSummaryCopyWithImpl<_ProgressSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProgressSummary&&(identical(other.totalCompleted, totalCompleted) || other.totalCompleted == totalCompleted)&&(identical(other.totalCompletedLength, totalCompletedLength) || other.totalCompletedLength == totalCompletedLength));
}


@override
int get hashCode {
    return Object.hash(runtimeType,totalCompleted,totalCompletedLength);
}

@override
String toString() {
    return 'ProgressSummary(totalCompleted: $totalCompleted, totalCompletedLength: $totalCompletedLength)';
}


}

/// @nodoc
abstract mixin class _$ProgressSummaryCopyWith<$Res> implements $ProgressSummaryCopyWith<$Res> {
  factory _$ProgressSummaryCopyWith(_ProgressSummary value, $Res Function(_ProgressSummary) _then) = __$ProgressSummaryCopyWithImpl;
@override @useResult
$Res call({
 int totalCompleted, Duration totalCompletedLength
});




}
/// @nodoc
class __$ProgressSummaryCopyWithImpl<$Res>
    implements _$ProgressSummaryCopyWith<$Res> {
  __$ProgressSummaryCopyWithImpl(this._self, this._then);

  final _ProgressSummary _self;
  final $Res Function(_ProgressSummary) _then;

/// Create a copy of ProgressSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalCompleted = null,Object? totalCompletedLength = null,}) {
  return _then(_ProgressSummary(
totalCompleted: null == totalCompleted ? _self.totalCompleted : totalCompleted // ignore: cast_nullable_to_non_nullable
as int,totalCompletedLength: null == totalCompletedLength ? _self.totalCompletedLength : totalCompletedLength // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

// dart format on
