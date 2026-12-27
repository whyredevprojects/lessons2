import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_sections/text_sections.dart';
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

  test('a declared hasLabels loads no chapter', () async {
    final book = _Book({'c1': _plain('a'), 'c2': _plain('b')});
    final container = ProviderContainer(
      overrides: textShellOverrides(
        source: book,
        title: (_) => 'T',
        layout: const SectionedTextLayout(hasLabels: false),
      ),
    );
    addTearDown(container.dispose);
    expect(await container.read(bookHasLabelsProvider.future), isFalse);
    expect(book.loaded, isEmpty);
  });

  group('showSectionHeadings', () {
    test('shown by default; a hide persists', () async {
      final store = MemoryTextSettingsStore();
      var container = ProviderContainer(
        overrides: [textSettingsStoreProvider.overrideWithValue(store)],
      );
      expect(container.read(showSectionHeadings.provider), isTrue);
      await container.read(showSectionHeadings.provider.notifier).set(false);
      container.dispose();
      container = ProviderContainer(
        overrides: [textSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      expect(container.read(showSectionHeadings.provider), isFalse);
    });

    test('a choice saved while headings were a core setting is kept, '
        'through the core\'s own writes', () async {
      final dir = Directory.systemTemp.createTempSync('text_sections_test');
      addTearDown(() => dir.deleteSync(recursive: true));
      Hive.init(dir.path);
      addTearDown(Hive.close);
      // The box as the app wrote it before: six plain values.
      final box = await Hive.openBox<Object>(HiveTextSettingsStore.boxName);
      await box.putAll({
        'preferredSeriesId': 's1',
        'followAlong': true,
        'fontScale': 1.2,
        'showSectionHeadings': false,
        'lastReadChapter': 'chapter_02',
        'lastReadLine': 'l9',
      });
      await box.close();
      final store = await HiveTextSettingsStore.open();
      final container = ProviderContainer(
        overrides: [textSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      await container.read(textSettingsProvider.notifier).setFontScale(1.3);
      expect(container.read(showSectionHeadings.provider), isFalse);
      expect(container.read(textSettingsProvider).fontScale, 1.3);
      await Hive.close();
      final reopened = await HiveTextSettingsStore.open();
      expect(
        showSectionHeadings.decode(reopened.readValue(showSectionHeadings.key)),
        isFalse,
      );
    });
  });
}
