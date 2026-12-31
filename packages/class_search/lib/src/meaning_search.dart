import 'dart:convert';

import 'package:http/http.dart' as http;

/// A part of a class near to a question in meaning, as the server names it.
typedef NearPart = ({String id, Duration at, String? en, String? he});

/// What the server found: the [parts], nearest first, and what it searched for
/// where that depended on the day ("this week's parsha"); else null.
typedef NearFound = ({List<NearPart> parts, String? searchedFor});

/// The archive's search by meaning (chassidus-archive `sites/apps/search`):
/// the question is sent, and nothing about who asks.
class MeaningSearch {
  MeaningSearch(this.server, {http.Client? client})
    : _client = client ?? http.Client();

  final Uri server;
  final http.Client _client;

  static const _patience = Duration(seconds: 10);

  /// No parts when nothing there is near.
  Future<NearFound> near(String text) async {
    final url = server.replace(
      path: '/v1/search',
      queryParameters: {'q': text},
    );
    final response = await _client.get(url).timeout(_patience);
    if (response.statusCode != 200) {
      throw http.ClientException('${response.statusCode}', url);
    }
    final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
    return (
      parts: [
        for (final hit in (body['hits'] as List).cast<Map<String, Object?>>())
          nearPart(hit),
      ],
      searchedFor: (body['meant'] as Map?)?['q'] as String?,
    );
  }
}

/// The place that [json] names, of a search's or an answer's.
NearPart nearPart(Map<String, Object?> json) {
  final [en, he] = (json['title']! as List).cast<String?>();
  return (
    id: json['id']! as String,
    at: Duration(milliseconds: ((json['s']! as num) * 1000).round()),
    en: en,
    he: he,
  );
}
