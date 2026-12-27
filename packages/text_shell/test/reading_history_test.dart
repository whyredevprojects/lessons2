import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
