import 'dart:convert';

import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart' show formatLength;

/// One thing to do in a [Goal]: a class, a chapter, whatever its kind's
/// ids name.
final class GoalItem {
  const GoalItem(this.id, {this.seconds = 0, this.followed = false});

  final String id;

  /// How long it takes to hear; 0 when it has no length of its own. Kept
  /// here, so that what is left of a goal is known without its catalog.
  final int seconds;

  /// Whether it is here because one of [Goal.sources] has it, rather than
  /// picked itself.
  final bool followed;
}

/// Several items of a [Goal] that are one thing to learn: the classes on one
/// maamar, or a whole section. Its page shows them under one name.
final class GoalGroup {
  const GoalGroup(this.name, {this.source, this.ids = const []});

  final String name;

  /// The page whose items these are, one of [Goal.sources]: what the page gets
  /// later is in the group too. Null for a group of just [ids].
  final String? source;
  final List<String> ids;
}

/// What a listener set out to learn: a named list, in order.
///
/// What was picked for it stays. A page it was set from is followed: what the
/// page gets later is more to do, even in a goal that was finished
/// ([following]).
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
    this.removed = const {},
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

  /// What was chosen for it, by its kind's own keys (a teacher, say), and
  /// [groups] and [byAi]: a version of the app that doesn't know a key keeps it
  /// when it saves or syncs the goal, as it wouldn't a new field.
  final Map<String, String> options;

  /// The pages it was set from, all of each, by their keys: it follows them,
  /// and such a page says that it is a goal already.
  final Set<String> sources;

  /// What the listener took out of it, that its [sources] don't bring back.
  final Set<String> removed;

  static const _groups = 'groups';
  static const _ai = 'ai';

  /// Its groups. An item is in the first that has it, or in none.
  List<GoalGroup> get groups {
    try {
      return [
        for (final g in jsonDecode(options[_groups] ?? '[]') as List)
          GoalGroup(
            (g as Map)['n'] as String,
            source: g['s'] as String?,
            ids: [...(g['i'] as List? ?? const []).cast<String>()],
          ),
      ];
    } on Object {
      return const [];
    }
  }

  /// Whether AI chose what it was set with.
  bool get byAi => options.containsKey(_ai);

  Goal madeByAi() => copyWith(options: {...options, _ai: '1'});

  /// With [groups] in place of those it has.
  Goal grouped(List<GoalGroup> groups) => copyWith(
    options: {
      for (final MapEntry(:key, :value) in options.entries)
        if (key != _groups) key: value,
      if (groups.isNotEmpty)
        _groups: jsonEncode([
          for (final g in groups)
            {'n': g.name, if (g.source != null) 's': g.source else 'i': g.ids},
        ]),
    },
  );

  /// The [kind] of a goal with items of several kinds. Its items, sources,
  /// [removed] and [groups] are named with their kind in front ([idIn]).
  /// Versions of the app from before it don't show such a goal, but keep it.
  static const mixedKind = 'mixed';

  static String idIn(String kind, String id) => '$kind/$id';
  static String kindOfItem(String id) => id.split('/').first;
  static String bareId(String id) => id.substring(id.indexOf('/') + 1);

  /// The goal that the id of a part of it ([of]) leads to.
  static String wholeId(String id) => id.split(_partMark).first;
  static const _partMark = '#';

  /// [itemId] of [kind] as this goal calls it.
  String itemIdIn(String kind, String itemId) =>
      this.kind == mixedKind ? idIn(kind, itemId) : itemId;

  Goal _named(String id, String kind, String? Function(String) name) =>
      Goal(
        id: id,
        name: this.name,
        kind: kind,
        items: [
          for (final i in items)
            if (name(i.id) case final its?)
              GoalItem(its, seconds: i.seconds, followed: i.followed),
        ],
        createdAt: createdAt,
        usedAt: usedAt,
        options: options,
        sources: {for (final s in sources) ?name(s)},
        removed: {for (final r in removed) ?name(r)},
      ).grouped([
        for (final g in groups)
          if (g.source == null)
            GoalGroup(g.name, ids: [for (final i in g.ids) ?name(i)])
          else if (name(g.source!) case final source?)
            GoalGroup(g.name, source: source),
      ]);

  /// This goal, able to have items of other kinds too.
  Goal mixed() => kind == mixedKind
      ? this
      : _named(id, mixedKind, (name) => idIn(kind, name));

  /// What [kind] has of it: itself, or of a mixed one a goal of just its
  /// items, whose id leads back here (`goalProvider` knows it). Null for none.
  Goal? of(String kind) {
    if (this.kind == kind) return this;
    if (this.kind != mixedKind) return null;
    final part = _named(
      '$id$_partMark$kind',
      kind,
      (name) => kindOfItem(name) == kind ? bareId(name) : null,
    );
    return part.items.isEmpty ? null : part;
  }

  bool has(String itemId) => items.any((i) => i.id == itemId);

  Goal copyWith({
    String? name,
    List<GoalItem>? items,
    DateTime? usedAt,
    Map<String, String>? options,
    Set<String>? sources,
    Set<String>? removed,
  }) => Goal(
    id: id,
    name: name ?? this.name,
    kind: kind,
    items: items ?? this.items,
    createdAt: createdAt,
    usedAt: usedAt ?? this.usedAt,
    options: options ?? this.options,
    sources: sources ?? this.sources,
    removed: removed ?? this.removed,
  );

  /// With those of [more] that it doesn't have, after its own.
  Goal adding(List<GoalItem> more, {Set<String> sources = const {}}) {
    final all = {for (final i in items) i.id: i};
    for (final i in more) {
      // One picked itself stays when a page it is also on loses it.
      if (all[i.id]?.followed ?? true) all[i.id] = i;
    }
    return copyWith(
      items: [...all.values],
      sources: {...this.sources, ...sources},
      removed: removed.difference({for (final i in more) i.id}),
    );
  }

  /// Without [itemId], whatever its [sources] have.
  Goal removing(String itemId) => copyWith(
    items: [
      for (final i in items)
        if (i.id != itemId) i,
    ],
    removed: {...removed, if (sources.isNotEmpty) itemId},
  );

  /// Without [group], that has [itemIds] now, and without following its page.
  Goal removingGroup(GoalGroup group, Set<String> itemIds) =>
      copyWith(
        items: [
          for (final i in items)
            if (!itemIds.contains(i.id)) i,
        ],
        sources: sources.difference({group.source}),
      ).grouped([
        for (final g in groups)
          if (g.source != group.source ||
              g.name != group.name ||
              g.ids.join('|') != group.ids.join('|'))
            g,
      ]);

  /// With what its [sources] have now, by [found]; itself when that changes
  /// nothing. What is new comes after what it follows on its page.
  ///
  /// A source that isn't in [found], or is empty there, couldn't be read:
  /// then nothing is taken out, since it may be what that one has.
  Goal following(Map<String, List<GoalItem>> found) {
    final pages = [
      for (final source in sources)
        if (found[source] case final page? when page.isNotEmpty) page,
    ];
    if (pages.isEmpty) return this;
    final now = {
      for (final page in pages)
        for (final i in page) i.id: i,
    };
    final complete = pages.length == sources.length;
    final next = [
      for (final i in items)
        if (!i.followed)
          i
        else if (now[i.id] case final fresh?)
          GoalItem(i.id, seconds: fresh.seconds, followed: true)
        else if (!complete)
          i,
    ];
    final have = {for (final i in next) i.id};
    for (final page in pages) {
      final ids = {for (final i in page) i.id};
      // Before anything of the page, or after the rest of the goal.
      var at = next.indexWhere((n) => ids.contains(n.id));
      if (at < 0) at = next.length;
      String? before;
      for (final i in page) {
        if (removed.contains(i.id)) continue;
        if (have.add(i.id)) {
          if (before != null) at = next.indexWhere((n) => n.id == before) + 1;
          next.insert(at, GoalItem(i.id, seconds: i.seconds, followed: true));
        }
        before = i.id;
      }
    }
    return _same(items, next) ? this : copyWith(items: next);
  }

  static bool _same(List<GoalItem> a, List<GoalItem> b) {
    if (a.length != b.length) return false;
    for (final (n, i) in a.indexed) {
      if (i.id != b[n].id || i.seconds != b[n].seconds) return false;
    }
    return true;
  }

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
      for (final i in items) [i.id, i.seconds, if (i.followed) 1],
    ],
    'created': createdAt.millisecondsSinceEpoch,
    'used': usedAt.millisecondsSinceEpoch,
    if (options.isNotEmpty) 'options': options,
    if (sources.isNotEmpty) 'sources': [...sources],
    if (removed.isNotEmpty) 'removed': [...removed],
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
          for (final [String id, num seconds, ...followed]
              in json['items'] as List)
            GoalItem(
              id,
              seconds: seconds.toInt(),
              followed: followed.isNotEmpty,
            ),
        ],
        createdAt: _date(json['created']),
        usedAt: _date(json['used']),
        options: (json['options'] as Map? ?? const {}).cast(),
        sources: {...(json['sources'] as List? ?? const []).cast<String>()},
        removed: {...(json['removed'] as List? ?? const []).cast<String>()},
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
