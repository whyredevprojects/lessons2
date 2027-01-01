import 'dart:convert';

import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:http/http.dart' as http;
import 'package:playlists/playlists.dart' show PlaylistRefusal, PlaylistRefused;

import 'chooser.dart';

/// The archive's server (chassidus-archive `sites/apps/search`), asked with
/// the [token] of the listener's account.
class GoalServer implements GoalChooser {
  GoalServer(
    this.server, {
    required this.token,
    required this.languages,
    required this.lecture,
    required this.titled,
    required this.openSignIn,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final Uri server;
  final String? token;

  @override
  final List<String> languages;

  /// The app's class of this id; null when it has none.
  final Lecture? Function(String id) lecture;

  /// The one of two titles that suits the interface.
  final String Function(String? en, String? he) titled;
  final void Function(BuildContext context) openSignIn;
  final http.Client _client;

  /// The server gives the model a minute.
  static const _patience = Duration(seconds: 75);
  static const _soon = Duration(seconds: 15);

  /// The server takes no more.
  static const _mostDone = 20000;

  @override
  bool get signedIn => token != null;

  @override
  Future<ChosenGoal> choose(
    GoalWish wish, {
    Iterable<String> done = const [],
  }) async {
    if (!signedIn) throw const PlaylistRefused(PlaylistRefusal.signIn);
    try {
      final r = await _post({
        'topic': wish.topic,
        'level': wish.level.code,
        'langs': wish.languages,
        'done': [...done.take(_mostDone)],
      }, _patience);
      final body = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, Object?>;
      if (r.statusCode != 200) {
        throw PlaylistRefused(PlaylistRefusal.of(body['error']));
      }
      return ChosenGoal(
        wish: (
          topic: body['topic']! as String,
          level: wish.level,
          languages: wish.languages,
        ),
        classes: [
          for (final c in (body['items']! as List).cast<Map<String, Object?>>())
            ?_class(c),
        ],
        othersNear: (body['outside']! as num) > 0,
        key: body['key'] as String?,
      );
    } on PlaylistRefused {
      rethrow;
    } on Object {
      throw const PlaylistRefused(PlaylistRefusal.failed);
    }
  }

  /// Null for what this version of the app, or its catalog, doesn't know.
  ChosenClass? _class(Map<String, Object?> c) {
    final ids = (c['ids'] as List?)?.cast<String>() ?? const [];
    final lectures = [for (final id in ids) ?lecture(id)];
    if (lectures.isEmpty || lectures.length < ids.length) return null;
    String? said(Object? pair) {
      if (pair is! List) return null;
      final [en, he] = pair.cast<String?>();
      return en == null && he == null ? null : titled(en, he);
    }

    return ChosenClass(
      lectures: lectures,
      name: said(c['name']),
      line: said(c['line']) ?? '',
    );
  }

  @override
  Future<bool> report(ChosenGoal goal) async {
    try {
      final r = await _post({
        'report': goal.key,
        'topic': goal.wish.topic,
      }, _soon);
      return r.statusCode == 200;
    } on Object {
      return false;
    }
  }

  @override
  void signIn(BuildContext context) => openSignIn(context);

  Future<http.Response> _post(Object body, Duration patience) => _client
      .post(
        server.replace(path: '/v1/goals'),
        headers: {
          'authorization': 'Bearer $token',
          'content-type': 'application/json',
        },
        body: jsonEncode(body),
      )
      .timeout(patience);
}
