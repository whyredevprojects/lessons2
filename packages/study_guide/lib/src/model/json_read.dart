/// Lenient readers for the study files' JSON: a value of the wrong type
/// reads as absent, so an unknown or malformed field never fails a whole
/// file. Only a file's shape (an object at the top, its schema version) is
/// strict.
library;

Map<String, Object?>? asMap(Object? v) =>
    v is Map ? v.cast<String, Object?>() : null;

List<Object?> asList(Object? v) => v is List ? v : const [];

String? asString(Object? v) => v is String ? v : null;

/// A non-empty string, else null.
String? asText(Object? v) => v is String && v.isNotEmpty ? v : null;

double? asNum(Object? v) => v is num && v.isFinite ? v.toDouble() : null;

List<String> asStrings(Object? v) => [
  for (final e in asList(v))
    if (e is String) e,
];

/// The top-level object of [json], checked for schema version 1: absent is
/// taken as 1 (the index has none), any other value is a
/// [FormatException], as is anything but an object.
Map<String, Object?> topLevel(Object? json, String what) {
  final map = asMap(json);
  if (map == null) throw FormatException('$what: not a JSON object');
  final version = map['schemaVersion'];
  if (version != null && version != 1) {
    throw FormatException('$what: schemaVersion $version, not 1');
  }
  return map;
}
