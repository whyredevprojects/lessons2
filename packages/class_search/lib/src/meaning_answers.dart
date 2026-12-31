import 'dart:convert';

import 'package:http/http.dart' as http;

import 'answer_source.dart';
import 'meaning_search.dart';

typedef WrittenAnswer = ({
  List<List<AnswerPiece>> paragraphs,
  List<({int number, NearPart part})> sources,
  String? key,
  ({int id, DateTime at})? saved,
  Uri? link,
  String? question,
});
typedef WrittenBefore = ({
  String question,
  bool reported,
  WrittenAnswer answer,
});

/// The same server's answers (chassidus-archive `sites/apps/search`), asked
/// for with the [token] of the listener's account.
class MeaningAnswers {
  MeaningAnswers(this.server, {this.token, http.Client? client})
    : _client = client ?? http.Client();

  final Uri server;
  final String? token;
  final http.Client _client;

  /// The server gives the model a minute.
  static const _patience = Duration(seconds: 75);

  static const _refusals = {
    'month': AnswerRefusal.month,
    'day': AnswerRefusal.day,
    'user_month': AnswerRefusal.userMonth,
    'user_day': AnswerRefusal.userDay,
    'signin': AnswerRefusal.signIn,
    'short': AnswerRefusal.short,
  };

  Uri get _url => server.replace(path: '/v1/answers');
  Uri get _reports => server.replace(path: '/v1/reports');
  Uri get _saved => server.replace(path: '/v1/saved');
  Uri get _shared => server.replace(path: '/v1/shared');
  Map<String, String> get _who => {
    if (token case final token?) 'authorization': 'Bearer $token',
  };

  /// Null when the server gives no answers, or none can reach it.
  Future<AnswersNow?> now() async {
    try {
      final r = await _client
          .get(_url, headers: _who)
          .timeout(const Duration(seconds: 10));
      if (r.statusCode != 200) return null;
      final body = _body(r);
      return AnswersNow(
        signedIn: body['signed_in']! as bool,
        why: switch (body['why']) {
          null => null,
          final why => _refusals[why] ?? AnswerRefusal.failed,
        },
        leftToday: (body['left'] as Map?)?['day'] as int?,
      );
    } on Object {
      return null;
    }
  }

  /// Throws [AnswerRefused].
  Future<WrittenAnswer> ask(String text) async {
    try {
      final r = await _client
          .post(
            _url,
            headers: {..._who, 'content-type': 'application/json'},
            body: jsonEncode({'q': text}),
          )
          .timeout(_patience);
      final body = _body(r);
      if (r.statusCode != 200) {
        throw AnswerRefused(_refusals[body['error']] ?? AnswerRefusal.failed);
      }
      return _written(body);
    } on AnswerRefused {
      rethrow;
    } on Object {
      throw const AnswerRefused(AnswerRefusal.failed);
    }
  }

  static WrittenAnswer _written(Map<String, Object?> body) => (
    paragraphs: [
      for (final p in (body['paragraphs']! as List).cast<List<Object?>>())
        [
          for (final x in p)
            x is num
                ? (text: '', source: x.toInt())
                : (text: x! as String, source: null),
        ],
    ],
    sources: [
      for (final s in (body['sources']! as List).cast<Map<String, Object?>>())
        (number: s['n']! as int, part: nearPart(s)),
    ],
    key: body['key'] as String?,
    saved: switch ((body['id'], body['at'])) {
      (final int id, final int at) => (
        id: id,
        at: DateTime.fromMillisecondsSinceEpoch(at),
      ),
      _ => null,
    },
    link: switch (body['link']) {
      final String link => Uri.tryParse(link),
      _ => null,
    },
    question: body['q'] as String?,
  );

  /// What the account asked before, the last first; empty when there is no
  /// account or the server doesn't say.
  Future<List<WrittenBefore>> saved() async {
    if (token == null) return const [];
    try {
      final r = await _client
          .get(_saved, headers: _who)
          .timeout(const Duration(seconds: 10));
      if (r.statusCode != 200) return const [];
      return [
        for (final x
            in (_body(r)['saved']! as List).cast<Map<String, Object?>>())
          (
            question: x['q']! as String,
            reported: x['reported']! as bool,
            answer: _written(x),
          ),
      ];
    } on Object {
      return const [];
    }
  }

  /// Deletes one, or with null all of them. False when that is not certain.
  Future<bool> deleteSaved(int? id) async {
    try {
      final r = await _client
          .delete(
            _saved.replace(
              queryParameters: id == null ? {'all': '1'} : {'id': '$id'},
            ),
            headers: _who,
          )
          .timeout(const Duration(seconds: 10));
      return r.statusCode == 200;
    } on Object {
      return false;
    }
  }

  /// Makes one public: the link to it. Null when that failed.
  Future<Uri?> share(int id) async {
    try {
      final r = await _client
          .post(
            _shared,
            headers: {..._who, 'content-type': 'application/json'},
            body: jsonEncode({'id': id}),
          )
          .timeout(const Duration(seconds: 10));
      if (r.statusCode != 200) return null;
      return Uri.parse(_body(r)['link']! as String);
    } on Object {
      return null;
    }
  }

  /// Takes it down. False when that is not certain.
  Future<bool> unshare(int id) async {
    try {
      final r = await _client
          .delete(
            _shared.replace(queryParameters: {'id': '$id'}),
            headers: _who,
          )
          .timeout(const Duration(seconds: 10));
      return r.statusCode == 200;
    } on Object {
      return false;
    }
  }

  /// False when it didn't get there.
  Future<bool> report(String text, String key) async {
    try {
      final r = await _client
          .post(
            _reports,
            headers: {..._who, 'content-type': 'application/json'},
            body: jsonEncode({'q': text, 'key': key}),
          )
          .timeout(const Duration(seconds: 10));
      return r.statusCode == 200;
    } on Object {
      return false;
    }
  }

  static Map<String, Object?> _body(http.Response r) =>
      jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, Object?>;
}
