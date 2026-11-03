import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'topics_providers.g.dart';

/// Where class topics come from. Null by default (no topics anywhere); an
/// app that has them overrides this.
@Riverpod(keepAlive: true)
LectureTopicsSource? lectureTopicsSource(Ref ref) => null;

/// The topics of [lectureId], or null when the app has no topics source, the
/// class has none, or they could not be loaded. Not kept alive: a class
/// whose topics could not be loaded (offline) is asked again the next time
/// it is shown.
@riverpod
Future<LectureTopics?> lectureTopics(Ref ref, String lectureId) async {
  final source = ref.watch(lectureTopicsSourceProvider);
  if (source == null) return null;
  try {
    final topics = await source.topicsFor(lectureId);
    return topics == null || topics.topics.isEmpty ? null : topics;
  } on Object {
    return null;
  }
}
