import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/reader/reader_providers.dart';
import 'package:text_shell/text_shell.dart';

/// A book whose chapters are given by key; no alignments.
class _Book implements TextSource {
  _Book(this.chapters);

  final Map<String, List<TextNode>> chapters;
  final loaded = <String>[];

  @override
  Future<List<String>> chapterKeys() async => chapters.keys.toList();

  @override
  Future<Chapter> chapter(String key) async {
    loaded.add(key);
    return chapters[key]!;
  }

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async => null;
}

List<TextNode> _plain(String id) => [
  TextNode(
    children: [TextLine(id: id, text: 'שורה')],
  ),
];

List<TextNode> _labelled(String id) => [
  TextNode(
    label: 'הקדמה',
    children: [TextLine(id: id, text: 'שורה')],
  ),
];

void main() {
  group('HiveTextSettingsStore', () {
    test('section headings show by default and a hide persists', () async {
      final dir = Directory.systemTemp.createTempSync('text_settings_test');
      addTearDown(() => dir.deleteSync(recursive: true));
      Hive.init(dir.path);
      addTearDown(Hive.close);

      var store = await HiveTextSettingsStore.open();
      expect(store.read().showSectionHeadings, isTrue);
      await store.write(
        store.read().copyWith(showSectionHeadings: false, fontScale: 1.2),
      );
      await Hive.close();

      store = await HiveTextSettingsStore.open();
      expect(store.read().showSectionHeadings, isFalse);
      expect(store.read().fontScale, 1.2);
    });
  });

  group('bookHasLabelsProvider', () {
    Future<(bool, _Book)> hasLabels(
      Map<String, List<TextNode>> chapters,
    ) async {
      final book = _Book(chapters);
      final container = ProviderContainer(
        overrides: [textSourceProvider.overrideWithValue(book)],
      );
      addTearDown(container.dispose);
      return (await container.read(bookHasLabelsProvider.future), book);
    }

    test('true when only a later chapter has labels', () async {
      final (has, _) = await hasLabels({
        'c1': _plain('a'),
        'c2': _labelled('b'),
      });
      expect(has, isTrue);
    });

    test('stops at the first labelled chapter', () async {
      final (has, book) = await hasLabels({
        'c1': _labelled('a'),
        'c2': _plain('b'),
      });
      expect(has, isTrue);
      expect(book.loaded, ['c1']);
    });

    test('false when no chapter has labels', () async {
      final (has, _) = await hasLabels({'c1': _plain('a'), 'c2': _plain('b')});
      expect(has, isFalse);
    });
  });
}
