import 'dart:convert';
import 'dart:math';

import 'package:hive_ce/hive_ce.dart';

import 'saved_data.dart';

/// What the journal knows of one thing.
final class JournalEntry {
  const JournalEntry(this.at, this.sign, {this.waiting = false});

  /// When it last changed (ms), here or on another device.
  final int at;

  /// The [Saved.sign] it had then; null for deleted.
  final String? sign;

  /// Whether the server hasn't had it yet.
  final bool waiting;
}

/// What the account has, by kind and key, as far as this device knows. What
/// is saved here is compared with it, so the stores don't have to say what
/// was edited: anything else than the journal has is an edit.
class Journal {
  Journal(this._box) {
    for (final key in _box.keys) {
      final id = '$key';
      final split = id.indexOf(' ');
      try {
        final json = jsonDecode(_box.get(key)!) as Map<String, dynamic>;
        (_all[id.substring(0, split)] ??= {})[id.substring(
          split + 1,
        )] = JournalEntry(
          json['a'] as int,
          json['s'] as String?,
          waiting: json['w'] == 1,
        );
      } on Object {
        // One that can't be read is as good as none.
      }
    }
  }

  final Box<String> _box;
  final _all = <String, Map<String, JournalEntry>>{};

  JournalEntry? of(String kind, String key) => _all[kind]?[key];

  /// The keys of each kind that wait for the server.
  Iterable<(String kind, String key, JournalEntry entry)> get waiting sync* {
    for (final MapEntry(key: kind, value: entries) in _all.entries) {
      for (final MapEntry(:key, value: entry) in entries.entries) {
        if (entry.waiting) yield (kind, key, entry);
      }
    }
  }

  bool get hasWaiting => waiting.isNotEmpty;

  Future<void> put(String kind, String key, JournalEntry entry) {
    (_all[kind] ??= {})[key] = entry;
    return _box.put(
      '$kind $key',
      jsonEncode({'a': entry.at, 's': entry.sign, if (entry.waiting) 'w': 1}),
    );
  }

  Future<void> _forget(String kind, String key) {
    _all[kind]?.remove(key);
    return _box.delete('$kind $key');
  }

  Future<void> clear() {
    _all.clear();
    return _box.clear();
  }

  /// Forgets what is missing after some of [data] was lost on the device: it
  /// isn't deleted, and comes back from the server. So do the settings, which
  /// are never missing but may be back at how the app came.
  Future<void> forgetLost(SavedData data) async {
    for (final kind in data.kinds) {
      final here = kind.read();
      for (final MapEntry(:key, value: entry) in [...?_all[kind.id]?.entries]) {
        if (kind.ofDevice || (entry.sign != null && here[key] == null)) {
          await _forget(kind.id, key);
        }
      }
    }
  }

  /// Notes what was edited since the last time, at [now] unless it says when;
  /// of the device's [settings] only when asked. All of it is noted by the
  /// time this returns, though not yet on the disk.
  Future<void> note(SavedData data, int now, {bool settings = true}) {
    final writes = <Future<void>>[];
    for (final kind in data.kinds) {
      if (kind.ofDevice && !settings) continue;
      final here = kind.read();
      for (final MapEntry(:key, value: saved) in here.entries) {
        final known = of(kind.id, key);
        if (known != null && known.sign == saved.sign) continue;
        // After what it replaces, even on a clock that is behind.
        final at = max(saved.at ?? now, (known?.at ?? 0) + 1);
        writes.add(
          put(kind.id, key, JournalEntry(at, saved.sign, waiting: true)),
        );
      }
      // Nobody deletes a setting.
      if (kind.ofDevice) continue;
      for (final MapEntry(:key, value: known) in [...?_all[kind.id]?.entries]) {
        final sign = known.sign;
        if (sign == null || here.containsKey(key)) continue;
        writes.add(
          kind.crowdedOut?.call(sign) ?? false
              ? _forget(kind.id, key)
              : put(
                  kind.id,
                  key,
                  JournalEntry(max(now, known.at + 1), null, waiting: true),
                ),
        );
      }
    }
    return Future.wait(writes);
  }
}
