import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/sections/section_providers.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';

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

/// Opens Hive in a fresh temporary directory for one test.
void _hiveInTemp() {
  final dir = Directory.systemTemp.createTempSync('text_settings_test');
  addTearDown(() => dir.deleteSync(recursive: true));
  Hive.init(dir.path);
  addTearDown(Hive.close);
}

void main() {
  group('TextPref', () {
    test('decodes its own type, a number as a double, else the default', () {
      final flag = TextPref<bool>('x.flag', true);
      expect(flag.decode(false), isFalse);
      expect(flag.decode(null), isTrue);
      expect(flag.decode('no'), isTrue);
      final scale = TextPref<double>('x.scale', 1.0);
      expect(scale.decode(2), 2.0);
      expect(scale.decode(1.5), 1.5);
      expect(scale.decode('big'), 1.0);
      final count = TextPref<int>('x.count', 3);
      expect(count.decode(1.5), 3);
      final names = TextPref<List<String>>('x.names', const []);
      expect(names.decode(<Object>['a', 'b']), ['a', 'b']);
      expect(names.decode(<Object>['a', 1]), isEmpty);
    });

    Future<void> roundTrip(TextSettingsStore Function() open) async {
      final flag = TextPref<bool>('x.flag', true);
      final names = TextPref<List<String>>('x.names', const []);
      final store = open();
      var container = ProviderContainer(
        overrides: [textSettingsStoreProvider.overrideWithValue(store)],
      );
      expect(container.read(flag.provider), isTrue);
      await container.read(flag.provider.notifier).set(false);
      await container.read(names.provider.notifier).set(['a']);
      expect(container.read(flag.provider), isFalse);
      // The core settings' own write leaves the preference alone.
      await store.write(const TextSettings(fontScale: 1.3));
      container.dispose();

      container = ProviderContainer(
        overrides: [textSettingsStoreProvider.overrideWithValue(open())],
      );
      addTearDown(container.dispose);
      expect(container.read(flag.provider), isFalse);
      expect(container.read(names.provider), ['a']);
      expect(container.read(textSettingsProvider).fontScale, 1.3);
    }

    test('round trip in memory', () async {
      final store = MemoryTextSettingsStore();
      await roundTrip(() => store);
    });

    test('round trip in Hive', () async {
      _hiveInTemp();
      final store = await HiveTextSettingsStore.open();
      await roundTrip(() => store);
      await Hive.close();
      final reopened = await HiveTextSettingsStore.open();
      expect(reopened.readValue('x.flag'), isFalse);
    });

    test('reads a box written before preferences had their own keys', () async {
      _hiveInTemp();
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
      final headings = TextPref<bool>('showSectionHeadings', true);
      expect(container.read(headings.provider), isFalse);
      expect(
        container.read(textSettingsProvider).lastRead,
        const ReadingPlace('chapter_02', 'l9'),
      );
    });
  });

  group('HiveTextSettingsStore', () {
    test('section headings show by default and a hide persists', () async {
      _hiveInTemp();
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
