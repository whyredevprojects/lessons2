import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'infrastructure_providers.dart';

part 'completion_providers.g.dart';

/// The single Hive watch on the completions box. Whatever else is worked out
/// from completions watches this, so the UI never opens more than one
/// `box.watch()` however many widgets show them.
@riverpod
Stream<List<CompletionItem>> completionsList(Ref ref) =>
    ref.watch(userStateDataSourceProvider).watchCompletions();

@riverpod
Future<Set<String>> completedLectureIds(Ref ref) async {
  final completions = await ref.watch(completionsListProvider.future);
  return completions.map((i) => i.lectureId).toSet();
}

@riverpod
Stream<bool> isLectureCompleted(Ref ref, String lectureId) =>
    ref.watch(userStateDataSourceProvider).watchCompleted(lectureId);
