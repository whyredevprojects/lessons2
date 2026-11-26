import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';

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
    test('the core settings persist', () async {
      _hiveInTemp();
      var store = await HiveTextSettingsStore.open();
      expect(store.read().fontScale, 1.0);
      await store.write(store.read().copyWith(fontScale: 1.2));
      await Hive.close();

      store = await HiveTextSettingsStore.open();
      expect(store.read().fontScale, 1.2);
    });

    test('a core write keeps a setting the core no longer owns (section '
        'headings, now the sections layout\'s preference)', () async {
      _hiveInTemp();
      final box = await Hive.openBox<Object>(HiveTextSettingsStore.boxName);
      // A box as the app wrote it while headings were a core setting.
      await box.putAll({
        'preferredSeriesId': 's1',
        'followAlong': true,
        'fontScale': 1.0,
        'showSectionHeadings': false,
        'lastReadChapter': 'chapter_02',
      });
      await box.close();
      final store = await HiveTextSettingsStore.open();
      await store.write(store.read().copyWith(fontScale: 1.4));
      expect(store.readValue('showSectionHeadings'), isFalse);
      await Hive.close();
      final reopened = await HiveTextSettingsStore.open();
      expect(reopened.readValue('showSectionHeadings'), isFalse);
      expect(reopened.read().fontScale, 1.4);
      expect(reopened.read().preferredSeriesId, 's1');
      expect(reopened.read().preferredTeacher, isNull);
    });

    test('keeps the saved series\' teacher', () async {
      _hiveInTemp();
      var store = await HiveTextSettingsStore.open();
      await store.write(
        const TextSettings(preferredSeriesId: '90', preferredTeacher: 'W'),
      );
      await Hive.close();
      store = await HiveTextSettingsStore.open();
      expect(store.read().preferredSeriesId, '90');
      expect(store.read().preferredTeacher, 'W');
    });
  });
}
