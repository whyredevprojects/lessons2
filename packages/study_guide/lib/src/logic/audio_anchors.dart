import '../model/study_model.dart';
import 'study_now.dart';

/// [seconds] as "4:28" (or "1:04:28").
String clockTime(double seconds) {
  final s = seconds.floor();
  final h = s ~/ 3600, m = (s % 3600) ~/ 60, sec = s % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(sec)}' : '$m:${two(sec)}';
}

/// A phrase of a guide: phrase [phrase] of passage [passage] of section
/// [section].
typedef PhraseKey = ({int section, int passage, int phrase});

/// The phrases of a guide one class is saying at a moment: each phrase
/// whose audio is that class's and whose stretch (from its start, up to
/// its end) holds the moment. A phrase without a start, or without an end
/// after it, is never said.
final class PhraseTimeline {
  PhraseTimeline._(this.lectureId, this._entries);

  factory PhraseTimeline(StudyGuide guide, String lectureId) {
    final entries = <({PhraseKey key, double start, double end})>[];
    for (final (s, section) in guide.sections.indexed) {
      for (final (p, passage) in section.passages.indexed) {
        for (final (i, phrase) in passage.phraseList.indexed) {
          final a = phrase.audio;
          final start = a?.start, end = a?.end;
          if (a?.lecture != lectureId || start == null || end == null) {
            continue;
          }
          if (end <= start) continue;
          entries.add((
            key: (section: s, passage: p, phrase: i),
            start: start,
            end: end,
          ));
        }
      }
    }
    entries.sort((a, b) => a.start.compareTo(b.start));
    return PhraseTimeline._(lectureId, List.unmodifiable(entries));
  }

  final String lectureId;
  final List<({PhraseKey key, double start, double end})> _entries;

  bool get isEmpty => _entries.isEmpty;

  /// The phrases being said at [seconds]; empty for none.
  PhrasesSaid at(double seconds) {
    final keys = <PhraseKey>{};
    for (final e in _entries) {
      if (e.start > seconds) break;
      if (seconds < e.end) keys.add(e.key);
    }
    return keys.isEmpty ? PhrasesSaid.none : PhrasesSaid(keys);
  }
}

/// The phrases a class is saying now ([PhraseTimeline.at]), equal by
/// value, so a provider of it changes only when they do.
final class PhrasesSaid {
  const PhrasesSaid(this.keys);

  static const none = PhrasesSaid({});

  final Set<PhraseKey> keys;

  bool get isEmpty => keys.isEmpty;

  /// Those of passage [passage] of section [section], by phrase index.
  Set<int> inPassage(int section, int passage) => {
    for (final k in keys)
      if (k.section == section && k.passage == passage) k.phrase,
  };

  @override
  bool operator ==(Object other) =>
      other is PhrasesSaid &&
      other.keys.length == keys.length &&
      other.keys.containsAll(keys);

  @override
  int get hashCode => Object.hashAllUnordered(keys);

  @override
  String toString() => 'PhrasesSaid($keys)';
}

/// The phrases of a passage highlighted now: those on the lines being read
/// ([lines]; the reader's follow along) and those the class is saying
/// ([said], by index; where he gives a phrase's English, which can be after
/// he has read on).
Set<int> highlightedPhrases(
  List<StudyGuidePhrase> phrases,
  Set<String> lines,
  Set<int> said,
) => {
  ...phrasesOnLines(phrases, lines),
  for (final i in said)
    if (i < phrases.length) i,
};

/// Where section [section] starts in the classes: the first of its phrases'
/// and blocks' (main) audio with a start, in class order (the guide's
/// classes as [lectures] orders them; others after, in the order the
/// section cites them), then by start. Null when none has one.
StudyGuideAudio? sectionStart(
  StudyGuideSection section,
  List<String> lectures,
) {
  final order = [...lectures];
  int rank(String lecture) {
    var i = order.indexOf(lecture);
    if (i < 0) {
      order.add(lecture);
      i = order.length - 1;
    }
    return i;
  }

  StudyGuideAudio? best;
  void consider(StudyGuideAudio? a) {
    final start = a?.start;
    if (a == null || start == null) return;
    final r = rank(a.lecture);
    if (best == null) {
      best = a;
      return;
    }
    final br = rank(best!.lecture);
    if (r < br || (r == br && start < best!.start!)) best = a;
  }

  for (final p in section.passages) {
    for (final phrase in p.phraseList) {
      consider(phrase.audio);
    }
    for (final b in p.blocks) {
      consider(b.main);
    }
  }
  return best;
}
