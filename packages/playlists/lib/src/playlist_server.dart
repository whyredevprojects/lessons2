import 'dart:convert';

import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:http/http.dart' as http;

import 'playlist.dart';

/// The archive's server (chassidus-archive `sites/apps/search`), asked with
/// the [token] of the listener's account.
class PlaylistServer implements PlaylistSource {
  PlaylistServer(
    this.server, {
    required this.token,
    required this.languages,
    required this.lecture,
    required this.titled,
    required this.page,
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
  final Uri Function(String classId, Duration at) page;
  final void Function(BuildContext context) openSignIn;
  final http.Client _client;

  /// The server gives the model a minute.
  static const _patience = Duration(seconds: 75);
  static const _soon = Duration(seconds: 15);

  static const _refusals = {
    'month': PlaylistRefusal.month,
    'day': PlaylistRefusal.day,
    'user_month': PlaylistRefusal.userMonth,
    'user_day': PlaylistRefusal.userDay,
    'signin': PlaylistRefusal.signIn,
    'short': PlaylistRefusal.short,
    'topic': PlaylistRefusal.topic,
    'help': PlaylistRefusal.help,
  };

  Uri get _url => server.replace(path: '/v1/playlists');
  Uri get _shared => server.replace(path: '/v1/playlists/shared');
  Map<String, String> get _who => {'authorization': 'Bearer $token'};

  @override
  bool get signedIn => token != null;

  @override
  Future<List<PlaylistTopic>> all() async {
    if (!signedIn) return const [];
    final r = await _client.get(_url, headers: _who).timeout(_soon);
    if (r.statusCode != 200) {
      throw http.ClientException('playlists: ${r.statusCode}', _url);
    }
    return [
      for (final t
          in (_body(r)['topics']! as List).cast<Map<String, Object?>>())
        ?_topic(t),
    ];
  }

  @override
  Future<({int? made, PlaylistTopic? topic})> make(
    String topic,
    List<String> languages, {
    Iterable<String> heard = const [],
  }) async {
    if (!signedIn) throw const PlaylistRefused(PlaylistRefusal.signIn);
    try {
      final r = await _post(_url, {
        'topic': topic,
        'langs': languages,
        'heard': [...heard],
      }, _patience);
      final body = _body(r);
      if (r.statusCode != 200) {
        throw PlaylistRefused(
          _refusals[body['error']] ?? PlaylistRefusal.failed,
        );
      }
      return (
        made: body['id'] as int?,
        topic: switch (body['topic']) {
          final Map<String, Object?> t => _topic(t),
          _ => null,
        },
      );
    } on PlaylistRefused {
      rethrow;
    } on Object {
      throw const PlaylistRefused(PlaylistRefusal.failed);
    }
  }

  @override
  Future<bool> delete({int? id, int? topic}) => _done(
    () => _client.delete(
      _url.replace(
        queryParameters: id != null ? {'id': '$id'} : {'topic': '$topic'},
      ),
      headers: _who,
    ),
  );

  @override
  Future<Uri?> share(int id) async {
    try {
      final r = await _post(_shared, {'id': id}, _soon);
      if (r.statusCode != 200) return null;
      return Uri.parse(_body(r)['link']! as String);
    } on Object {
      return null;
    }
  }

  @override
  Future<bool> unshare(int id) => _done(
    () => _client.delete(
      _shared.replace(queryParameters: {'id': '$id'}),
      headers: _who,
    ),
  );

  @override
  Future<bool> report(int id) =>
      _done(() => _post(_url, {'report': id}, _soon));

  @override
  Uri classPage(String classId, Duration at) => page(classId, at);

  @override
  void signIn(BuildContext context) => openSignIn(context);

  Future<http.Response> _post(Uri url, Object body, Duration patience) =>
      _client
          .post(
            url,
            headers: {..._who, 'content-type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(patience);

  Future<bool> _done(Future<http.Response> Function() ask) async {
    try {
      return (await ask().timeout(_soon)).statusCode == 200;
    } on Object {
      return false;
    }
  }

  /// Null for a topic with nothing in it.
  PlaylistTopic? _topic(Map<String, Object?> t) {
    final playlists = [
      for (final p in (t['playlists']! as List).cast<Map<String, Object?>>())
        Playlist(
          id: p['id']! as int,
          number: p['n']! as int,
          at: DateTime.fromMillisecondsSinceEpoch(p['at']! as int),
          languages: (p['langs']! as List).cast(),
          link: switch (p['link']) {
            final String link => Uri.tryParse(link),
            _ => null,
          },
          parts: [
            for (final x in (p['parts']! as List).cast<Map<String, Object?>>())
              _part(x),
          ],
        ),
    ];
    if (playlists.isEmpty) return null;
    return PlaylistTopic(
      id: t['id']! as int,
      topic: t['topic']! as String,
      languages: (t['langs']! as List).cast(),
      more: t['more'] as int?,
      playlists: playlists,
    );
  }

  PlaylistPart _part(Map<String, Object?> x) {
    final [en, he] = (x['title']! as List).cast<String?>();
    final id = x['id']! as String;
    return PlaylistPart(
      classId: id,
      entry: x['i']! as int,
      start: Duration(seconds: (x['s']! as num).round()),
      end: Duration(seconds: (x['e']! as num).round()),
      title: titled(en, he),
      language: x['lang']! as String,
      lecture: lecture(id),
    );
  }

  static Map<String, Object?> _body(http.Response r) =>
      jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, Object?>;
}
