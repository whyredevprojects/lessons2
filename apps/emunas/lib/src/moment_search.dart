import 'dart:convert';

import 'package:emunas_data/emunas_data.dart';
import 'package:http/http.dart' as http;

/// The site with the search inside the shiurim, whose server the app asks too
/// (the emunas repository, `workers/api`).
final searchServer = Uri.parse('https://analyze.emunas.com');

/// A place in a shiur, timed from its start: the parts of one that was
/// recorded in several are one after the other.
typedef NearMoment = ({String shiurId, Duration at, LocalizedText title});

/// The search inside the shiurim, by their words and by meaning. What is typed
/// is sent, with the languages to look in, and nothing about who asks.
class MomentSearch {
  MomentSearch(this.server, {http.Client? client})
    : _client = client ?? http.Client();

  final Uri server;
  final http.Client _client;

  static const _patience = Duration(seconds: 10);

  /// The most the server takes.
  static const _longest = 200;

  /// What has a title of its own that says what is there.
  static const _kinds = 'section,question,story';

  /// Nearest first; empty when nothing there is near. [languages] of the
  /// recordings, or null for all.
  Future<List<NearMoment>> near(String text, {Set<String>? languages}) async {
    final url = server.replace(
      path: '/api/search',
      queryParameters: {
        'q': String.fromCharCodes(text.runes.take(_longest)),
        'kind': _kinds,
        'limit': '50',
        if (languages != null) 'audio': languages.join(','),
      },
    );
    final response = await _client.get(url).timeout(_patience);
    final body = switch (response.statusCode) {
      200 || 400 => jsonDecode(utf8.decode(response.bodyBytes)) as Map,
      final other => throw http.ClientException('$other', url),
    };
    // Nothing to look for in it: signs only, say.
    if (response.statusCode == 400 && body['param'] == 'q') return const [];
    return [
      for (final found
          in (body['results'] as List).cast<Map<String, Object?>>())
        if (_title(found['title']! as Map<String, Object?>) case final title
            when title.byLanguage.isNotEmpty)
          (
            shiurId: found['shiurId']! as String,
            at: Duration(milliseconds: ((found['t']! as num) * 1000).round()),
            title: title,
          ),
    ];
  }

  static LocalizedText _title(Map<String, Object?> json) => Localized({
    for (final MapEntry(key: language, value: text) in json.entries)
      if (text is String) language: text,
  });
}
