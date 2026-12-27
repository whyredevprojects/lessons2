import 'dart:io';
import 'dart:typed_data';

import 'package:chassidus_archive/src/archive_tree.dart';
import 'package:chassidus_archive/src/catalog_index.dart';
import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:chassidus_archive_snapshot/chassidus_archive_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/package_root.dart';

/// The pages of the whole bundled catalog: what the shape of the real data
/// can break.
void main() {
  final root = packageRoot('chassidus_archive_snapshot');
  Uint8List load(String asset) => File.fromUri(
    root.resolve(
      asset.replaceFirst('packages/chassidus_archive_snapshot/', ''),
    ),
  ).readAsBytesSync();

  final catalog = parseCatalog(load(catalogAsset));
  final tree = ArchiveTree(CatalogIndex(catalog));

  /// Every page that can be reached from the home page.
  final pages = <String, List<Entry>>{};
  final from = <String, String>{};
  void visit(String id) {
    if (pages.containsKey(id)) return;
    final page = pages[id] = tree.entries(tree.scope(id)!);
    for (final e in page.whereType<FolderEntry>()) {
      from.putIfAbsent(e.id, () => id);
      visit(e.id);
    }
  }

  for (final home in tree.home) {
    visit(home.id);
  }

  test('every class can be reached, by its speaker too', () {
    final reached = <int>{
      for (final page in pages.values)
        for (final e in page)
          ...switch (e) {
            ClassEntry(:final row) => [row],
            SeriesEntry(:final rows) => rows,
            FolderEntry() => const [],
          },
    };
    expect(reached.length, catalog.recordings.length);
  });

  test('no page is empty or too long to look through', () {
    for (final MapEntry(key: id, value: page) in pages.entries) {
      expect(page, isNotEmpty, reason: id);
      expect(page.length, lessThanOrEqualTo(300), reason: id);
    }
  });

  test('no line hides the times a speaker taught one thing', () {
    Subject? repeated(Iterable<int> rows) {
      final seen = <Subject, Round>{};
      for (final r in rows.map((i) => catalog.recordings[i])) {
        if (r.round case final round?) {
          if (!identical(seen.putIfAbsent(round.about, () => round), round)) {
            return round.about;
          }
        }
      }
      return null;
    }

    final wrong = <String>[];
    var rounds = 0;
    for (final MapEntry(key: id, value: page) in pages.entries) {
      final scope = tree.scope(id)!;
      if (scope.round != null) rounds++;
      // A series on a whole sefer goes through its chapters.
      if (!const {'section', 'piece'}.contains(scope.subject?.facet)) continue;
      for (final e in page.whereType<SeriesEntry>()) {
        if (e.group.recordings.map((r) => r.speaker).toSet().length > 1) {
          continue;
        }
        final about = repeated(e.rows);
        if (about != null && about == scope.subject) {
          wrong.add('$id: ${e.group.id}');
        }
      }
    }
    expect(wrong, isEmpty);
    expect(rounds, greaterThan(500));
  });

  test('a folder has as many classes as it says', () {
    final wrong = [
      for (final MapEntry(key: id, value: page) in pages.entries)
        for (final e in page.whereType<FolderEntry>())
          if (tree.count(e.id) != e.count)
            '$id > ${e.id}: ${e.count}, has ${tree.count(e.id)}',
    ];
    expect(wrong, isEmpty);
  });

  test('the page above is one that lists this one', () {
    final wrong = <String>[];
    for (final id in from.keys) {
      final up = tree.above(tree.scope(id)!);
      // A page with few classes lists them itself, with no pages under it.
      if (up != null && tree.entries(up).every((e) => e is! FolderEntry)) {
        continue;
      }
      if (up == null ||
          !tree.entries(up).any((e) => e is FolderEntry && e.id == id)) {
        wrong.add('$id: ${up?.id}, from ${from[id]}');
      }
    }
    printOnFailure(wrong.take(40).join('\n'));
    expect(wrong.length, lessThan(from.length ~/ 50));
  });

  test('all the classes under a page are the ones it counts', () {
    for (final id in [
      for (final e in tree.home) e.id,
      ...pages.keys.take(200),
    ]) {
      final under = tree.inOrder(tree.scope(id)!);
      expect(under.toSet(), hasLength(under.length), reason: id);
      expect(under, hasLength(tree.count(id)), reason: id);
    }
  });

  test('a class and its series are found again without a way to them', () {
    // Whether the page has it, or only is its speaker's.
    var listed = 0;
    var tried = 0;
    for (var i = 0; i < catalog.recordings.length; i += 37) {
      final group = catalog.recordings[i].group;
      final page = tree.scope(tree.pageOf(i, group: group))!;
      tried++;
      if (tree
          .entries(page)
          .any(
            (e) => switch (e) {
              ClassEntry(:final row) =>
                row == i ||
                    (group?.recordings.any((r) => r.index == row) ?? false),
              SeriesEntry(group: final g) => identical(g, group),
              FolderEntry() => false,
            },
          )) {
        listed++;
      } else {
        printOnFailure('${catalog.recordings[i].id} ${group?.id} ${page.id}');
      }
    }
    expect(tried - listed, lessThan(5));
  });
}
