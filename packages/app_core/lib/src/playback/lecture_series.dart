import 'package:data_models/data_models.dart';

/// The series [lecture] is played in, when its parent is one that lists it.
///
/// A lecture's `parentId` is a series or a navigation tag (the breadcrumbs'
/// rule); a series parent is the only one that tells what comes next inside
/// it, so a class reached without its series (a class page, a link, a
/// restored class) is still followed through its series. Only an id that is
/// not a series is taken as a tag: a data source reports that with
/// [ContentNotFoundException], and any other failure is the caller's.
Future<Series?> seriesOfLecture(
  ContentDataSource source,
  Lecture lecture,
) async {
  final parent = lecture.parentId;
  if (parent == null) return null;
  final Series series;
  try {
    series = await source.getSeries(parent);
  } on ContentNotFoundException {
    return null;
  }
  return series.lectureRefs.contains(lecture.id) ? series : null;
}
