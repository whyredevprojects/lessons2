import 'dart:convert';

import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart' show formatLength;

/// One thing to do in a [Goal]: a class, a chapter, whatever its kind's
/// ids name.
final class GoalItem {
  const GoalItem(this.id, {this.seconds = 0});

  final String id;

  /// How long it takes to hear; 0 when it has no length of its own. Kept
  /// here, so that what is left of a goal is known without its catalog.
  final int seconds;
}

/// What a listener set out to learn: a named list, in order.
///
/// The list is fixed when the goal is set. A section that gets new classes
/// later doesn't move the goal's end away from someone who nearly reached it.
final class Goal {
  const Goal({
    required this.id,
    required this.name,
    required this.kind,
    required this.items,
    required this.createdAt,
    required this.usedAt,
    this.options = const {},
    this.sources = const {},
  });

  final String id;
  final String name;

  /// The id of the `GoalKind` its items are of.
  final String kind;

  /// Each once.
  final List<GoalItem> items;
  final DateTime createdAt;

  /// When it was last gone on with (or set): the latest is offered first.
  final DateTime usedAt;

  /// What was chosen for it, by its kind's own keys (a teacher, say).
  final Map<String, String> options;

  /// The pages it was set from, all of each, by their keys: such a page says
  /// that it is a goal already.
  final Set<String> sources;

  bool has(String itemId) => items.any((i) => i.id == itemId);

  Goal copyWith({
    String? name,
    List<GoalItem>? items,
    DateTime? usedAt,
    Map<String, String>? options,
    Set<String>? sources,
  }) => Goal(
    id: id,
    name: name ?? this.name,
    kind: kind,
    items: items ?? this.items,
    createdAt: createdAt,
    usedAt: usedAt ?? this.usedAt,
    options: options ?? this.options,
    sources: sources ?? this.sources,
  );

  /// With those of [more] that it doesn't have, after its own.
  Goal adding(List<GoalItem> more, {Set<String> sources = const {}}) {
    final have = {for (final i in items) i.id};
    return copyWith(
      items: [
        ...items,
        for (final i in more)
          if (have.add(i.id)) i,
      ],
      sources: {...this.sources, ...sources},
    );
  }

  /// Without [itemId]; what it was set from is then no longer all in it.
  Goal removing(String itemId) => copyWith(
    items: [
      for (final i in items)
        if (i.id != itemId) i,
    ],
    sources: const {},
  );

  /// The first of its items not among [doneAt] after the last one finished
  /// since the goal was set, from its start again past its end; null when
  /// all are done. Someone who starts in the middle goes on from there, and
  /// what they heard long before the goal doesn't decide where it starts.
  GoalItem? nextAfterLast(Map<String, DateTime> doneAt) {
    var last = -1;
    DateTime? lastAt;
    for (final (i, item) in items.indexed) {
      final at = doneAt[item.id];
      if (at == null || at.isBefore(createdAt)) continue;
      if (lastAt == null || !at.isBefore(lastAt)) {
        last = i;
        lastAt = at;
      }
    }
    for (var n = 1; n <= items.length; n++) {
      final item = items[(last + n) % items.length];
      if (!doneAt.containsKey(item.id)) return item;
    }
    return null;
  }

  String encode() => jsonEncode({
    'id': id,
    'name': name,
    'kind': kind,
    'items': [
      for (final i in items) [i.id, i.seconds],
    ],
    'created': createdAt.millisecondsSinceEpoch,
    'used': usedAt.millisecondsSinceEpoch,
    if (options.isNotEmpty) 'options': options,
    if (sources.isNotEmpty) 'sources': [...sources],
  });

  /// Null for what isn't a goal: one that can't be read must not lose the
  /// others.
  static Goal? decode(String text) {
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      return Goal(
        id: json['id'] as String,
        name: json['name'] as String,
        kind: json['kind'] as String,
        items: [
          for (final [String id, num seconds] in json['items'] as List)
            GoalItem(id, seconds: seconds.toInt()),
        ],
        createdAt: _date(json['created']),
        usedAt: _date(json['used']),
        options: (json['options'] as Map? ?? const {}).cast(),
        sources: {...(json['sources'] as List? ?? const []).cast<String>()},
      );
    } on Object {
      return null;
    }
  }

  static DateTime _date(Object? ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms! as int);
}

/// How far a goal is.
final class GoalStatus {
  const GoalStatus({
    required this.total,
    required this.doneAt,
    this.next,
    this.left,
    this.lately,
  });

  final int total;

  /// The items done, and when. Before 1971 for one whose time isn't known
  /// ([longAgo]).
  final Map<String, DateTime> doneAt;

  /// What to go on with; null once all is done, or nothing can be.
  final GoalNext? next;

  /// What is left, in words ("5 h left"), when that is known.
  final String? left;

  /// What was done of it in the last days, in words; null for nothing.
  final String? lately;

  int get done => doneAt.length;
  bool get finished => total > 0 && done >= total;

  /// When the last of it was done, when that is known.
  DateTime? get finishedAt {
    if (!finished) return null;
    final last = doneAt.values.reduce((a, b) => a.isAfter(b) ? a : b);
    return last.isAfter(longAgo) ? last : null;
  }

  /// For what a listener says they did, at a time they don't say: it isn't
  /// among what was done lately.
  static final longAgo = DateTime.fromMillisecondsSinceEpoch(0);

  /// The last days, that [lately] is about.
  static DateTime since() => DateTime.now().subtract(const Duration(days: 7));
}

final class GoalNext {
  const GoalNext(this.id, this.title, {this.hint, this.started = false});

  final String id;
  final String title;

  /// "25 min left", for one begun.
  final String? hint;
  final bool started;
}

/// How long a goal is. Of many hours, the minutes say nothing.
String goalLength(AppLocalizations words, int seconds) => formatLength(
  words,
  seconds < 10 * 3600 ? seconds : (seconds / 3600).round() * 3600,
);
