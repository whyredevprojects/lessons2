import 'package:chassidus_archive_data/chassidus_archive_data.dart';

import 'catalog_index.dart';

/// What a page of the archive is about: the classes that everything in it
/// holds for (this speaker, on this chapter), and which part of them it
/// lists. Its [id] says all of it, so a page is found again from a link.
final class Scope {
  const Scope._(this.parts, this.speaker, this.anySpeaker, this.subjects);

  /// Null for an id this catalog has no page for.
  static Scope? parse(String id, CatalogIndex index) {
    final parts = id.split(_joint);
    int? speaker;
    var anySpeaker = true;
    final subjects = <Subject>[];
    for (final (i, p) in parts.indexed) {
      if (_after(p, _round) case final round?) {
        final about = subjects.lastOrNull;
        if (about == null || index.round(speaker, about, round) == null) {
          return null;
        }
      }
      if (p == speakersPart && i == 0 || p.startsWith(viewMark)) continue;
      if (i == 0 && p == notListed) {
        anySpeaker = false;
      } else if (i == 0 && p.startsWith(_speakerMark)) {
        speaker = int.tryParse(p.substring(_speakerMark.length));
        if (index.speaker[speaker] == null) return null;
        anySpeaker = false;
      } else {
        final s = index.subject[p];
        if (s == null) return null;
        subjects.add(s);
      }
    }
    return Scope._(parts, speaker, anySpeaker, subjects);
  }

  static const _joint = '~';
  static const _speakerMark = 'sp.';
  static const viewMark = '@';

  static const speakersPart = 'speakers';
  static const notListed = 'sp.none';

  // Views: what a page lists of its classes, when not all.
  static const fewClasses = '@few';
  static const oneClass = '@one';
  static const teachers = '@teachers';
  static const series = '@series';
  static const rest = '@rest';
  static const _facet = '@facet.';
  static const _decade = '@decade.';
  static const _page = '@page.';
  static const _round = '@round.';

  static String speakerId(int? id) => id == null ? notListed : 'sp.$id';
  static String facetId(String facet) => '$_facet$facet';

  final List<String> parts;

  /// The one speaker; null too when [anySpeaker], or when the page is of the
  /// classes whose speaker isn't known.
  final int? speaker;
  final bool anySpeaker;

  /// Each class is under all of these.
  final List<Subject> subjects;

  String get id => parts.join(_joint);
  String get last => parts.last;

  bool get isSpeakers => parts.first == speakersPart;

  /// Whether the page is of the speakers its parent page lists apart, having
  /// few classes there.
  bool get isOfFew => last == fewClasses || last == oneClass;

  /// The subject the page is of; null for a speaker's own page, or a facet's.
  Subject? get subject => subjects.lastOrNull;

  /// The page of a whole facet (all the days, all the topics).
  String? get facet => parts.map((p) => _after(p, _facet)).nonNulls.firstOrNull;

  int? get decade => int.tryParse(_after(last, _decade) ?? '');
  int? get page => int.tryParse(_after(last, _page) ?? '');

  /// The [Round.id] of one of the times the speaker taught [subject].
  String? get round => _after(last, _round);

  static String? _after(String part, String mark) =>
      part.startsWith(mark) ? part.substring(mark.length) : null;

  // The ids of the pages under this one.

  String _with(String part) => '$id$_joint$part';

  String view(String name) => _with(name);
  String ofDecade(int decade) => _with('$_decade$decade');
  String ofPage(int page) => _with('$_page$page');
  String ofRound(Round round) => _with('$_round${round.id}');

  /// Of the classes here, those also under [s].
  String and(Subject s) => _with(s.id);

  /// The same, of one speaker.
  String by(int? speaker) => [
    speakerId(speaker),
    for (final p in parts)
      if (!const {teachers, fewClasses, oneClass}.contains(p)) p,
  ].join(_joint);

  /// The page of [s], which is under [subject] or in this [facet].
  String down(Subject s) {
    final to = parts.toList();
    while (to.isNotEmpty && to.last.startsWith(viewMark) && to.last != series) {
      to.removeLast();
    }
    if (to.lastOrNull == subject?.id && to.isNotEmpty) to.removeLast();
    return [...to, s.id].join(_joint);
  }

  /// The id of the page whose view [name] this page is, or is further in;
  /// null for none.
  String? baseOf(String name) {
    final at = parts.indexOf(name);
    return at < 1 ? null : parts.sublist(0, at).join(_joint);
  }

  /// The page this one is reached from; null for one on the home page. Going
  /// by the id alone: the Rebbe's page is the tree's exception.
  String? get parentId {
    if (parts.length == 1 && (isSpeakers || this.facet != null)) return null;
    final up = parts.sublist(0, parts.length - 1);
    if (parts.length == 1 && !anySpeaker) return speakersPart;
    final s = last.startsWith(viewMark) ? null : subject;
    if (s == null) {
      // What is left of a Rebbe's page after his sefarim is all there is of
      // it: the sefarim are listed one level up.
      if (last == rest && subject?.facet == 'rebbe') {
        return up.length > 1
            ? up.sublist(0, up.length - 1).join(_joint)
            : facetId('work');
      }
      return up.join(_joint);
    }
    final above = s.parent;
    if (above != null) {
      if (above.facet != 'rebbe') return [...up, above.id].join(_joint);
      if (s.facet != 'work') return [...up, above.id, rest].join(_joint);
    }
    if (subjects.length > 1 ||
        up.lastOrNull == series ||
        up.lastOrNull == rest) {
      return up.join(_joint);
    }
    final facet = switch (s.facet) {
      'rebbe' => 'work',
      'chumash' => 'parsha',
      final facet => facet,
    };
    if (up.isEmpty) return facetId(facet);
    return facet == 'work'
        ? up.join(_joint)
        : [...up, facetId(facet)].join(_joint);
  }
}
