import 'package:class_search/class_search.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:l10n/l10n.dart';

import 'emunas_content_data_source.dart';
import 'hebrew_year.dart';
import 'moment_search.dart';

/// The app's search: names from the catalog, on the device, and what is said
/// inside the classes from the [server]. It finds what [content] shows,
/// under the names it gives.
class EmunasSearch implements ClassSearchSource {
  EmunasSearch(this.content, {required this.names, required this.server});

  final EmunasContentDataSource content;
  final CatalogNames names;
  final MomentSearch server;

  static const _mostPages = 5;

  @override
  String get hint => content.words.pick(
    en:
        'Type a parsha, a time of the year, a title, or a question in your own '
        'words, in English, Yiddish or Hebrew.',
    he: 'כתבו פרשה, זמן, כותרת, או שאלה במילים שלכם, בעברית, ביידיש או באנגלית.',
  );

  /// All but a few recordings that nobody could make out.
  @override
  ({int inside, int all})? get covered => null;

  /// A folder of both languages is one page.
  @override
  List<FoundPage> pages(String text) => {
    for (final group in names.pages(text, hidden: content.hidden))
      if (content.pageOf(group) case (
        :final target,
        :final title,
        :final count,
      ))
        target: FoundPage(target: target, title: title, count: count),
  }.values.take(_mostPages).toList();

  @override
  FoundClasses classes(String text) {
    final found = names.classes(text, hidden: content.hidden);
    return FoundClasses(found.length, (i) => content.lectureOf(found[i]));
  }

  @override
  Future<FoundInside> moments(String text) async => FoundInside([
    for (final found in await server.near(text, languages: _shown))
      if (names.at(found.shiurId, found.at) case (:final of, :final at)
          when !content.hidden.contains(of.language))
        FoundMoment(
          lecture: content.lectureOf(of),
          at: at,
          title: found.title.pick(content.reader).value,
        ),
  ]);

  /// Null for all of them.
  Set<String>? get _shown => content.hidden.isEmpty
      ? null
      : names.languages.difference(content.hidden);
}

/// The names in the catalog, for finding them by how any of their words begin,
/// in every language the catalog has them in.
class CatalogNames {
  CatalogNames(EmunasCatalog catalog)
    : languages = {for (final area in catalog.areas) area.id} {
    for (final area in catalog.areas) {
      for (final group in area.items) {
        _add(group, area.id, '');
      }
    }
  }

  /// That the classes are in.
  final Set<String> languages;

  final _pages = <({EmunasGroup group, String area, List<String> names})>[];
  final _classes = <_Class>[];

  /// The recordings of each shiur, in order: one, unless it is in parts.
  final _recordings = <String, List<EmunasClass>>{};

  void _add(EmunasItem item, String area, String under) {
    switch (item) {
      case EmunasClass():
        _classes.add(_Class(item, area, under));
        (_recordings[item.shiurId] ??= []).add(item);
      case EmunasGroup(:final kind, :final title, :final items):
        final names = {
          for (final name in title.byLanguage.values) plainText(name),
        }.toList();
        // One shiur in parts is found by its parts.
        if (kind != EmunasGroupKind.parts) {
          _pages.add((group: item, area: area, names: names));
        }
        for (final child in items) {
          _add(child, area, '$under${names.join()}');
        }
    }
  }

  /// The recording that is playing at [time] of the shiur, whose parts are
  /// timed as one, and the place in it. Null for a shiur the app doesn't have.
  ({EmunasClass of, Duration at})? at(String shiurId, Duration time) {
    final recordings = _recordings[shiurId];
    if (recordings == null) return null;
    var at = time;
    for (final of in recordings) {
      if (at < of.duration || of == recordings.last) return (of: of, at: at);
      at -= of.duration;
    }
    return null;
  }

  /// Those with every word of [text], a name that is just it first; without
  /// the languages that are [hidden].
  List<EmunasGroup> pages(String text, {Set<String> hidden = const {}}) {
    final words = searchWords(text);
    if (words.isEmpty) return const [];
    final whole = plainText(text);
    final exact = <EmunasGroup>[];
    final others = <EmunasGroup>[];
    for (final (:group, :area, :names) in _pages) {
      if (hidden.contains(area)) continue;
      if (!names.any((n) => words.every(n.contains))) continue;
      (names.contains(whole) ? exact : others).add(group);
    }
    return [...exact, ...others];
  }

  /// The classes with every word of [text] in their title; then those with
  /// some in the other words shown with it; then those that need the name of
  /// the parsha, zman or series they are under, which finds none by itself:
  /// that has a page.
  List<EmunasClass> classes(String text, {Set<String> hidden = const {}}) {
    final words = searchWords(text);
    if (words.isEmpty) return const [];
    final found = [<EmunasClass>[], <EmunasClass>[], <EmunasClass>[]];
    for (final c in _classes) {
      if (hidden.contains(c.area)) continue;
      if (words.every(c.title.contains)) {
        found[0].add(c.of);
      } else if (words.every(c.shown.contains)) {
        found[1].add(c.of);
      } else if (words.any(c.shown.contains) &&
          words.every((w) => c.shown.contains(w) || c.under.contains(w))) {
        found[2].add(c.of);
      }
    }
    return [for (final some in found) ...some];
  }
}

class _Class {
  _Class(this.of, this.area, this.under)
    : title = [of.title, ?of.catalogTitle].map(plainText).join(),
      shown = [
        of.title,
        ?of.catalogTitle,
        ?of.heading,
        ?of.subtitle,
        if (of.perek case final perek?) 'perek פרק $perek',
        for (final year in of.years) '$year ${hebrewYear(year)}',
      ].map(plainText).join();

  final EmunasClass of;
  final String area;

  /// The names of what it is in, all as [plainText].
  final String under;
  final String title;
  final String shown;
}
