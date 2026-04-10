import 'package:freezed_annotation/freezed_annotation.dart';

part 'parent_ref.freezed.dart';
part 'parent_ref.g.dart';

@freezed
abstract class ParentRef with _$ParentRef {
  const factory ParentRef({
    required String parentId,
    required int displayOrder,
  }) = _ParentRef;

  factory ParentRef.fromJson(Map<String, dynamic> json) =>
      _$ParentRefFromJson(json);
}
