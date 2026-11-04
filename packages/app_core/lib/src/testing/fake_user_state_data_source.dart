import 'dart:async';

import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';

/// An in-memory [UserStateDataSource] that records what it is asked to
/// change. Like the Hive store, every `watch…` stream emits the current
/// value first, then each change.
///
/// Every member of the interface is implemented, so a new one is a compile
/// error here rather than a runtime surprise in a test.
class FakeUserStateDataSource implements UserStateDataSource {
  FakeUserStateDataSource({
    AppSettings settings = const AppSettings(),
    Iterable<CompletionItem> completions = const [],
    List<RecentItem> recents = const [],
    this.savedDuration = Duration.zero,
  }) : current = settings,
       _recents = List.of(recents) {
    for (final c in completions) {
      _completions[c.lectureId] = c;
    }
  }

  /// The stored settings; tests may set it directly (no change is emitted).
  AppSettings current;

  /// The duration [savePosition] stores when none is given.
  final Duration savedDuration;

  /// Every change asked of the store, plus [getPlaybackPosition] reads, as
  /// `name:args` (e.g. `markCompleted:a@100`, `clearPlaybackPosition:a`).
  final calls = <String>[];

  /// [savePlaybackPosition] calls, in order.
  final saves = <({String id, Duration position, Duration duration})>[];

  /// Saved positions, by lecture id.
  final positions = <String, PlaybackPositionItem>{};

  /// While set, [clearPlaybackPosition] waits for it before clearing.
  Completer<void>? clearGate;

  final _favorites = <String, FavoriteItem>{};
  List<RecentItem> _recents;
  final _completions = <String, CompletionItem>{};

  final _settingsChanges = StreamController<AppSettings>.broadcast();
  final _favoritesChanges = StreamController<void>.broadcast();
  final _recentsChanges = StreamController<void>.broadcast();
  final _positionChanges = StreamController<String>.broadcast();
  final _completionChanges = StreamController<void>.broadcast();

  /// Stores a position for [id] without recording a save.
  void savePosition(String id, Duration position, {Duration? duration}) =>
      positions[id] = PlaybackPositionItem(
        lectureId: id,
        position: position,
        duration: duration ?? savedDuration,
        updatedAt: DateTime(2026),
      );

  /// What [getRecentItems] returns; setting it emits on [watchRecents].
  List<RecentItem> get recents => List.unmodifiable(_recents);
  set recents(List<RecentItem> items) {
    _recents = List.of(items);
    _recentsChanges.add(null);
  }

  /// The stored completions; setting them emits on the completion streams.
  List<CompletionItem> get completionItems =>
      List.unmodifiable(_completions.values);
  set completionItems(List<CompletionItem> items) {
    _completions
      ..clear()
      ..addEntries(items.map((c) => MapEntry(c.lectureId, c)));
    _completionChanges.add(null);
  }

  Stream<T> _watch<T>(Stream<void> changes, T Function() read) async* {
    yield read();
    yield* changes.map((_) => read());
  }

  // --- Favorites ---

  List<FavoriteItem> _sortedFavorites() =>
      _favorites.values.toList()
        ..sort((a, b) => b.savedAt.compareTo(a.savedAt));

  @override
  Future<List<FavoriteItem>> getFavorites() async => _sortedFavorites();

  @override
  Stream<List<FavoriteItem>> watchFavorites() =>
      _watch(_favoritesChanges.stream, _sortedFavorites);

  @override
  Stream<bool> watchFavorite(UserTarget target) =>
      _watch(
        _favoritesChanges.stream,
        () => _favorites.containsKey(target.key),
      ).distinct();

  @override
  Future<void> addFavorite(UserTarget target, String displayTitle) async {
    calls.add('addFavorite:${target.key}');
    _favorites[target.key] = FavoriteItem.of(
      target: target,
      title: displayTitle,
      savedAt: DateTime.now(),
    );
    _favoritesChanges.add(null);
  }

  @override
  Future<void> removeFavorite(UserTarget target) async {
    calls.add('removeFavorite:${target.key}');
    _favorites.remove(target.key);
    _favoritesChanges.add(null);
  }

  @override
  Future<bool> isFavorited(UserTarget target) async =>
      _favorites.containsKey(target.key);

  // --- Recents ---

  List<RecentItem> _sortedRecents() =>
      _recents.toList()..sort((a, b) => b.playedAt.compareTo(a.playedAt));

  @override
  Future<List<RecentItem>> getRecentItems() async => recents;

  @override
  Stream<List<RecentItem>> watchRecents() =>
      _watch(_recentsChanges.stream, _sortedRecents);

  @override
  Stream<bool> watchRecent(UserTarget target) =>
      _watch(
        _recentsChanges.stream,
        () => _recents.any((r) => r.targetKey == target.key),
      ).distinct();

  @override
  Future<void> recordRecent(UserTarget target, String displayTitle) async {
    calls.add('recordRecent:${target.key}');
    _recents
      ..removeWhere((r) => r.targetKey == target.key)
      ..add(
        RecentItem.of(
          target: target,
          title: displayTitle,
          playedAt: DateTime.now(),
        ),
      );
    _recentsChanges.add(null);
  }

  @override
  Future<void> removeRecent(UserTarget target) async {
    calls.add('removeRecent:${target.key}');
    _recents.removeWhere((r) => r.targetKey == target.key);
    _recentsChanges.add(null);
  }

  // --- Playback positions ---

  @override
  Future<PlaybackPositionItem?> getPlaybackPosition(String lectureId) async {
    calls.add('getPlaybackPosition:$lectureId');
    return positions[lectureId];
  }

  @override
  Stream<PlaybackPositionItem?> watchPlaybackPosition(String lectureId) =>
      _watch(
        _positionChanges.stream.where((id) => id == lectureId),
        () => positions[lectureId],
      );

  @override
  Future<void> savePlaybackPosition(
    String lectureId,
    Duration position, {
    required Duration duration,
  }) async {
    calls.add('savePlaybackPosition:$lectureId@${position.inMilliseconds}');
    saves.add((id: lectureId, position: position, duration: duration));
    savePosition(lectureId, position, duration: duration);
    _positionChanges.add(lectureId);
  }

  @override
  Future<void> clearPlaybackPosition(String lectureId) async {
    calls.add('clearPlaybackPosition:$lectureId');
    if (clearGate != null) await clearGate!.future;
    positions.remove(lectureId);
    _positionChanges.add(lectureId);
  }

  // --- Settings ---

  @override
  AppSettings get appSettings => current;

  @override
  Future<void> updateAppSettings(AppSettings settings) async {
    current = settings;
    _settingsChanges.add(settings);
  }

  @override
  Stream<AppSettings> watchAppSettings() async* {
    yield current;
    yield* _settingsChanges.stream;
  }

  // --- Completions ---

  @override
  Future<void> markCompleted(
    String lectureId, {
    required int durationSeconds,
  }) async {
    calls.add('markCompleted:$lectureId@$durationSeconds');
    if (_completions.containsKey(lectureId)) return;
    _completions[lectureId] = CompletionItem(
      lectureId: lectureId,
      completedAt: DateTime.now(),
      durationSeconds: durationSeconds,
    );
    _completionChanges.add(null);
  }

  @override
  Future<void> markUncompleted(String lectureId) async {
    calls.add('markUncompleted:$lectureId');
    _completions.remove(lectureId);
    _completionChanges.add(null);
  }

  @override
  Future<bool> isCompleted(String lectureId) async =>
      _completions.containsKey(lectureId);

  @override
  Stream<bool> watchCompleted(String lectureId) =>
      _watch(
        _completionChanges.stream,
        () => _completions.containsKey(lectureId),
      ).distinct();

  @override
  Future<List<CompletionItem>> getCompletions() async => completionItems;

  @override
  Stream<List<CompletionItem>> watchCompletions() =>
      _watch(_completionChanges.stream, () => completionItems);

  @override
  Future<void> resetCompletions(List<String> lectureIds) async {
    calls.add('resetCompletions:${lectureIds.join(',')}');
    _completions.removeWhere((id, _) => lectureIds.contains(id));
    _completionChanges.add(null);
  }
}
