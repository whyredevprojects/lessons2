import 'package:app_services/app_services.dart' show openWholeBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive_ce.dart';

/// Which chapters the reader marked done, and when. The reader's word is
/// what counts: scrolling to a chapter's end isn't learning it. One mark for
/// all the goals a chapter is in.
abstract interface class ChapterMarksStore {
  Map<String, DateTime> read();
  Future<void> write(String chapterKey, DateTime? at);
}

/// In memory: tests, and the default before an app overrides it.
class MemoryChapterMarksStore implements ChapterMarksStore {
  final _marks = <String, DateTime>{};

  @override
  Map<String, DateTime> read() => {..._marks};

  @override
  Future<void> write(String chapterKey, DateTime? at) async =>
      at == null ? _marks.remove(chapterKey) : _marks[chapterKey] = at;
}

/// In a Hive box of times by chapter key. Hive must already be initialised.
class HiveChapterMarksStore implements ChapterMarksStore {
  HiveChapterMarksStore._(this._box, {required this.lostSome});

  static const boxName = 'chapters_done';

  final Box<int> _box;

  static Future<HiveChapterMarksStore> open() async {
    final (:box, :lost) = await openWholeBox<int>(boxName);
    return HiveChapterMarksStore._(box, lostSome: lost);
  }

  /// Whether some were lost as it was opened, and not taken off by anyone.
  final bool lostSome;

  /// Each change to a mark.
  Stream<void> get edits => _box.watch();

  @override
  Map<String, DateTime> read() => {
    for (final key in _box.keys)
      '$key': DateTime.fromMillisecondsSinceEpoch(_box.get(key)!),
  };

  @override
  Future<void> write(String chapterKey, DateTime? at) => at == null
      ? _box.delete(chapterKey)
      : _box.put(chapterKey, at.millisecondsSinceEpoch);
}

final chapterMarksStoreProvider = Provider<ChapterMarksStore>(
  (ref) => MemoryChapterMarksStore(),
);

/// When each chapter marked done was, by its key.
final chapterMarksProvider =
    NotifierProvider<ChapterMarks, Map<String, DateTime>>(ChapterMarks.new);

class ChapterMarks extends Notifier<Map<String, DateTime>> {
  @override
  Map<String, DateTime> build() => ref.watch(chapterMarksStoreProvider).read();

  /// Marks [keys] done [at]; one already marked keeps its own time.
  Future<void> mark(Iterable<String> keys, DateTime at) {
    final added = [
      for (final key in keys)
        if (!state.containsKey(key)) key,
    ];
    state = {...state, for (final key in added) key: at};
    final store = ref.read(chapterMarksStoreProvider);
    return Future.wait([for (final key in added) store.write(key, at)]);
  }

  Future<void> unmark(Iterable<String> keys) {
    state = {...state}..removeWhere((key, _) => keys.contains(key));
    final store = ref.read(chapterMarksStoreProvider);
    return Future.wait([for (final key in keys) store.write(key, null)]);
  }
}
