import 'dart:async';
import 'dart:convert';

import 'package:app_services/app_services.dart';
import 'package:app_shell/app_shell.dart' show HiveLanguageFilterStore;
import 'package:data_models/data_models.dart';
import 'package:goals/goals.dart';
import 'package:text_goals/text_goals.dart' show HiveChapterMarksStore;

/// One thing as it is saved on this device.
final class Saved {
  const Saved(this.value, {String? sign, this.at}) : sign = sign ?? value;

  /// All of it, as the server and the other devices get it.
  final String value;

  /// Changes when the listener changes the thing, and only then: what the app
  /// itself brings up to date in [value] is no edit.
  final String sign;

  /// When it was saved (ms), when it says.
  final int? at;
}

/// One thing in a list of them: saved, or deleted (no [value]), and when.
final class SavedItem {
  const SavedItem(this.kind, this.key, this.value, this.at);

  final String kind;
  final String key;
  final String? value;
  final int at;

  Map<String, Object?> toJson() => {
    'kind': kind,
    'key': key,
    'value': value,
    'at': at,
  };

  /// Null for what isn't one.
  static SavedItem? fromJson(Object? json) => switch (json) {
    {
      'kind': final String kind,
      'key': final String key,
      'value': final String? value,
      'at': final num at,
    } =>
      SavedItem(kind, key, value, at.toInt()),
    _ => null,
  };
}

/// A kind of thing that is saved: how it is read from its store and written
/// back. The [id]s are on the server and on users' devices: never rename one.
final class SavedKind {
  const SavedKind(
    this.id, {
    required this.read,
    required this.write,
    this.signOf,
    this.ofDevice = false,
    this.latestWins = false,
    this.crowdedOut,
  });

  final String id;

  final Map<String, Saved> Function() read;

  /// The [Saved.sign] a value will have here, when that isn't the value;
  /// null for one it can't read.
  final String? Function(String value)? signOf;

  /// Saves the value at a key, or deletes it (null). Throws on a value it
  /// can't read. What is read right after it is called has the change.
  final Future<void> Function(String key, String? value) write;

  /// Whether it belongs to the device as much as to a person: it stays when
  /// they sign out.
  final bool ofDevice;

  /// Whether, of two that were saved apart, the later is right; else the one
  /// that is there stays.
  final bool latestWins;

  /// Whether one with this [Saved.sign] is missing only because the device
  /// keeps so many of them.
  final bool Function(String sign)? crowdedOut;
}

/// Everything the listener saved in the app, read from and written to the
/// stores the app itself uses.
class SavedData {
  SavedData({
    required this.user,
    required this.goals,
    required this.marks,
    this.languages,
  });

  final LocalUserStateDataSource user;
  final HiveGoalStore goals;
  final HiveChapterMarksStore marks;
  final HiveLanguageFilterStore? languages;

  /// Whether something was lost as the stores were opened: what is missing
  /// then was not deleted.
  bool get lostSome =>
      user.lostSome ||
      goals.lostSome ||
      marks.lostSome ||
      (languages?.lostSome ?? false);

  static const goal = 'goal';

  /// In the order they are written: a goal before when it was used.
  late final List<SavedKind> kinds = List.unmodifiable([
    SavedKind(
      goal,
      read: _readGoals,
      write: _writeGoal,
      signOf: (value) => switch (Goal.decode(value)) {
        final goal? => _signOf(goal),
        null => null,
      },
    ),
    SavedKind(
      'goal_used',
      read: () => {
        for (final g in goals.read())
          g.id: _timed({'t': _ms(g.usedAt)}, g.usedAt),
      },
      write: (key, value) async {
        final found = goals.read().where((g) => g.id == key).firstOrNull;
        if (value == null || found == null) return;
        await goals.save(found.copyWith(usedAt: _date(_map(value)['t'])));
      },
    ),
    SavedKind(
      'done',
      read: () => {
        for (final c in user.allCompletions)
          c.lectureId: Saved(
            jsonEncode({'t': _ms(c.completedAt), 'd': c.durationSeconds}),
          ),
      },
      write: (key, value) async {
        if (value == null) return user.markUncompleted(key);
        final json = _map(value);
        await user.putCompletion(
          CompletionItem(
            lectureId: key,
            completedAt: _date(json['t']),
            durationSeconds: _int(json['d']),
          ),
        );
      },
    ),
    SavedKind(
      'chapter',
      read: () => {
        for (final MapEntry(:key, value: at) in marks.read().entries)
          key: Saved(jsonEncode({'t': _ms(at)})),
      },
      write: (key, value) =>
          marks.write(key, value == null ? null : _date(_map(value)['t'])),
    ),
    SavedKind(
      'favorite',
      read: () => {
        for (final f in user.allFavorites)
          f.targetKey: _timed({
            'title': f.title,
            't': _ms(f.savedAt),
          }, f.savedAt),
      },
      write: (key, value) async {
        final target = UserTarget.parseKey(key);
        if (value == null) return user.removeFavorite(target);
        final json = _map(value);
        await user.putFavorite(
          FavoriteItem(
            targetKey: key,
            title: json['title'] as String,
            savedAt: _date(json['t']),
          ),
        );
      },
    ),
    SavedKind(
      'recent',
      latestWins: true,
      read: () => {
        for (final r in user.allRecents)
          r.targetKey: _timed({
            'title': r.title,
            't': _ms(r.playedAt),
          }, r.playedAt),
      },
      write: (key, value) async {
        final target = UserTarget.parseKey(key);
        if (value == null) return user.removeRecent(target);
        final json = _map(value);
        await user.putRecent(
          RecentItem(
            targetKey: key,
            title: json['title'] as String,
            playedAt: _date(json['t']),
          ),
        );
      },
      crowdedOut: (sign) {
        final all = user.allRecents;
        if (all.length < LocalUserStateDataSource.recentsCapacity) return false;
        final at = _date(_map(sign)['t']);
        return all.every((r) => !r.playedAt.isBefore(at));
      },
    ),
    SavedKind(
      'place',
      latestWins: true,
      read: () => {
        for (final p in user.allPlaces)
          p.lectureId: _timed({
            's': p.position.inMilliseconds,
            'd': p.duration.inMilliseconds,
            't': _ms(p.updatedAt),
          }, p.updatedAt),
      },
      write: (key, value) async {
        if (value == null) return user.clearPlaybackPosition(key);
        final json = _map(value);
        await user.putPlace(
          PlaybackPositionItem(
            lectureId: key,
            position: Duration(milliseconds: _int(json['s'])),
            duration: Duration(milliseconds: _int(json['d'])),
            updatedAt: _date(json['t']),
          ),
        );
      },
    ),
    SavedKind(
      'setting',
      ofDevice: true,
      read: () => {
        'autoplay': Saved(jsonEncode({'v': user.appSettings.autoplayNext})),
        'audio_version': Saved(
          jsonEncode({'v': user.appSettings.audioVersion}),
        ),
        if (languages?.read() case final shown?)
          'class_languages': Saved(jsonEncode({'v': shown})),
      },
      write: (key, value) async {
        if (value == null) return;
        final v = _map(value)['v'];
        final settings = user.appSettings;
        switch (key) {
          case 'autoplay':
            await user.updateAppSettings(
              settings.copyWith(autoplayNext: v as bool),
            );
          case 'audio_version':
            await user.updateAppSettings(
              settings.copyWith(audioVersion: v as String?),
            );
          case 'class_languages':
            await languages?.write((v as List<dynamic>).cast<String>());
        }
      },
    ),
  ]);

  SavedKind? kind(String id) => kinds.where((k) => k.id == id).firstOrNull;

  /// Each change, but for a place in a class.
  List<Stream<void>> get edits => [
    user.edits,
    goals.edits,
    marks.edits,
    ?languages?.edits,
  ];

  /// All a person saved here. An empty list for someone who only opened the
  /// app.
  List<SavedItem> all({int Function(String kind, String key)? at}) => [
    for (final kind in kinds)
      if (!kind.ofDevice)
        for (final MapEntry(:key, value: saved) in kind.read().entries)
          SavedItem(
            kind.id,
            key,
            saved.value,
            at?.call(kind.id, key) ?? saved.at ?? _ms(DateTime.now()),
          ),
  ];

  /// Writes [item], as [SavedKind.write] does; false when there is no reading it (a later version of the
  /// app's, say).
  Future<bool> write(SavedItem item) async {
    final kind = this.kind(item.kind);
    if (kind == null) return false;
    try {
      await kind.write(item.key, item.value);
      return true;
    } on Object {
      return false;
    }
  }

  /// Deletes all a person saved, and leaves the device's settings.
  Future<void> clear() async {
    await user.clear();
    await goals.setPlaying(null);
    for (final g in goals.read()) {
      await goals.delete(g.id);
    }
    for (final key in marks.read().keys) {
      await marks.write(key, null);
    }
  }

  /// Adds [items], saved apart from what is here, to it. Nothing here is lost:
  /// see each kind's [SavedKind.latestWins], and [_addGoal].
  Future<void> add(List<SavedItem> items) async {
    for (final kind in kinds) {
      if (kind.ofDevice) continue;
      final here = kind.read();
      for (final item in items) {
        final value = item.value;
        if (item.kind != kind.id || value == null) continue;
        if (kind.id == goal) {
          await _addGoal(value);
        } else if (here[item.key] case final mine?
            when !kind.latestWins || (mine.at ?? 0) >= item.at) {
          continue;
        } else {
          await write(item);
        }
      }
    }
  }

  /// Two goals of the same pages, of the same kind and choices, become one:
  /// the items of both, under the older's name.
  Future<void> _addGoal(String value) async {
    final added = Goal.decode(value);
    if (added == null) return;
    final same = goals
        .read()
        .where(
          (g) =>
              g.id == added.id ||
              (g.kind == added.kind &&
                  g.sources.isNotEmpty &&
                  _sameSet(g.sources, added.sources) &&
                  _sameMap(g.options, added.options)),
        )
        .firstOrNull;
    if (same == null) return goals.save(added);
    final older = added.createdAt.isBefore(same.createdAt) ? added : same;
    await goals.save(
      same
          .adding(added.items, sources: added.sources)
          .copyWith(
            name: older.name,
            usedAt: added.usedAt.isAfter(same.usedAt)
                ? added.usedAt
                : same.usedAt,
          ),
    );
  }

  Map<String, Saved> _readGoals() => {
    for (final g in goals.read()) g.id: Saved(_encoded(g), sign: _signOf(g)),
  };

  static const _longGoal = 150000;

  /// A goal of a huge page goes without what it only follows, which each
  /// device finds by itself: the server takes only so much for one thing.
  static String _encoded(Goal goal) {
    final all = goal.encode();
    if (all.length <= _longGoal) return all;
    return goal
        .copyWith(
          items: [
            for (final i in goal.items)
              if (!i.followed) i,
          ],
        )
        .encode();
  }

  static String _signOf(Goal g) => jsonEncode([
    g.name,
    g.kind,
    [
      for (final i in g.items)
        if (!i.followed) i.id,
    ],
    _sorted(g.sources),
    _sorted(g.removed),
    for (final key in _sorted(g.options.keys)) [key, g.options[key]],
  ]);

  Future<void> _writeGoal(String key, String? value) async {
    if (value == null) return goals.delete(key);
    final goal = Goal.decode(value);
    if (goal == null || goal.id != key) throw const FormatException('goal');
    final here = goals.read().where((g) => g.id == key).firstOrNull;
    // When it was used is a kind of its own.
    await goals.save(here == null ? goal : goal.copyWith(usedAt: here.usedAt));
  }

  static List<String> _sorted(Iterable<String> all) => [...all]..sort();

  static bool _sameSet(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  static bool _sameMap(Map<String, String> a, Map<String, String> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

  static Saved _timed(Map<String, Object?> json, DateTime at) =>
      Saved(jsonEncode(json), at: _ms(at));

  static Map<String, dynamic> _map(String value) =>
      jsonDecode(value) as Map<String, dynamic>;

  static int _int(Object? n) => (n as num? ?? 0).toInt();
  static int _ms(DateTime at) => at.millisecondsSinceEpoch;
  static DateTime _date(Object? ms) =>
      DateTime.fromMillisecondsSinceEpoch((ms! as num).toInt());
}
