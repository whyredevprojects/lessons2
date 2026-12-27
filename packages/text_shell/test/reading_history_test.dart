import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:text_shell/text_shell.dart';

void main() {
  ProviderContainer open(TextSettingsStore store) {
    final container = ProviderContainer(
      overrides: [textSettingsStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    return container;
  }

  List<ReadingPlace> places(ProviderContainer c) => [
    for (final r in c.read(recentlyReadProvider)) r.place,
  ];

  test(
    'each chapter read once, the latest first, kept on the device',
    () async {
      final store = MemoryTextSettingsStore();
      final settings = open(store).read(textSettingsProvider.notifier);
      await settings.setLastRead(const ReadingPlace('a', '1'));
      await settings.setLastRead(const ReadingPlace('b'));
      await settings.setLastRead(const ReadingPlace('a', '2'));

      final again = open(store);
      expect(places(again), const [ReadingPlace('a', '2'), ReadingPlace('b')]);
      expect(again.read(recentlyReadProvider).first.at, isNotNull);
      expect(
        again.read(textSettingsProvider).lastRead,
        const ReadingPlace('a', '2'),
      );
    },
  );

  test('starts from the place saved before there was a history', () async {
    final store = MemoryTextSettingsStore();
    await store.write(const TextSettings(lastRead: ReadingPlace('a', '1')));
    final container = open(store);
    expect(places(container), const [ReadingPlace('a', '1')]);
    await container
        .read(textSettingsProvider.notifier)
        .setLastRead(const ReadingPlace('b'));
    expect(places(open(store)), const [
      ReadingPlace('b'),
      ReadingPlace('a', '1'),
    ]);
  });

  test('is stored as devices already have it', () async {
    final dir = Directory.systemTemp.createTempSync('reading_history_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    Hive.init(dir.path);
    addTearDown(Hive.close);
    final box = await Hive.openBox<Object>(HiveTextSettingsStore.boxName);
    const stored = ['["a","1",1700000000000]', '["b",null,null]'];
    await box.put('recentlyRead', stored);
    await box.close();

    final store = await HiveTextSettingsStore.open();
    final history = ReadingHistory.read(store);
    expect(history.map((r) => r.place), const [
      ReadingPlace('a', '1'),
      ReadingPlace('b'),
    ]);
    expect(history.first.at?.millisecondsSinceEpoch, 1700000000000);
    expect(history.last.at, isNull);
    await ReadingHistory.write(store, history);
    expect(store.readValue('recentlyRead'), stored);
  });

  test('the same place read again is read now', () async {
    final store = MemoryTextSettingsStore();
    await store.write(const TextSettings(lastRead: ReadingPlace('a', '1')));
    final container = open(store);
    expect(container.read(recentlyReadProvider).single.at, isNull);
    await container
        .read(textSettingsProvider.notifier)
        .setLastRead(const ReadingPlace('a', '1'));
    expect(container.read(recentlyReadProvider).single.at, isNotNull);
  });

  test('an entry that can\'t be read costs only itself', () async {
    final store = MemoryTextSettingsStore();
    await store.writeValue(ReadingHistory.storeKey, [
      'not json',
      '["a"]',
      '["b","1",5]',
    ]);
    expect(places(open(store)), const [ReadingPlace('b', '1')]);
  });

  test('the oldest goes past its capacity', () {
    var history = <ReadChapter>[];
    for (var i = 0; i <= ReadingHistory.capacity; i++) {
      history = ReadingHistory.add(history, ReadChapter(ReadingPlace('$i')));
    }
    expect(history, hasLength(ReadingHistory.capacity));
    expect(history.last.place.chapterKey, '1');
  });
}
