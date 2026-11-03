import 'package:data_models/data_models.dart';

/// Picks the class autoplay moves on to when one finishes.
///
/// The default ([nextLectureResolverProvider]) walks the catalog tree
/// (`NextLectureFinder`). A shell with another notion of "next" (the text
/// shell stays within a chapter) overrides the provider.
abstract interface class NextLectureResolver {
  /// The lecture to play after [finished] (and the series it is played in),
  /// or null to stop. [seriesId] is the series [finished] was played in.
  Future<(Lecture, String?)?> findNext(Lecture finished, {String? seriesId});
}
