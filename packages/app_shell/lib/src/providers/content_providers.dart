import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'infrastructure_providers.dart';

part 'content_providers.g.dart';

@riverpod
Future<Lecture> lecture(Ref ref, String lectureId) {
  return ref.watch(contentDataSourceProvider).getLecture(lectureId);
}

@riverpod
Future<Series> series(Ref ref, String seriesId) {
  return ref.watch(contentDataSourceProvider).getSeries(seriesId);
}

@riverpod
Future<List<Lecture>> seriesLectures(Ref ref, String seriesId) {
  return ref.watch(contentDataSourceProvider).getSeriesLectures(seriesId);
}
