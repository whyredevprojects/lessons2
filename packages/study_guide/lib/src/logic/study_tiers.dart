import '../model/study_model.dart';

/// The two indexes the site publishes: [public], the series whose teacher
/// allowed publication, and [advanced], the series the reader sees only
/// once unlocked. Either is null when it can't be read (or, the advanced
/// one, isn't published).
final class StudyTiers {
  const StudyTiers({this.public, this.advanced});

  final StudyIndex? public;
  final StudyIndex? advanced;

  /// The advanced series not already public, in their index's order.
  List<StudyIndexSeries> get advancedSeries {
    final publicIds = {for (final s in public?.series ?? const []) s.id};
    return [
      for (final s in advanced?.series ?? const <StudyIndexSeries>[])
        if (!publicIds.contains(s.id)) s,
    ];
  }

  /// The index the reader chooses guides from: the public series, followed
  /// by the advanced ones when [withAdvanced]. Null when the public index
  /// can't be read and there is nothing advanced to show either.
  StudyIndex? indexFor({required bool withAdvanced}) {
    final extra = withAdvanced ? advancedSeries : const <StudyIndexSeries>[];
    if (extra.isEmpty) return public;
    return StudyIndex(
      series: List.unmodifiable([...?public?.series, ...extra]),
    );
  }
}
