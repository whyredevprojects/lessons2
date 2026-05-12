/// Thrown by [ContentDataSource] lookups when the requested id does not
/// resolve to a known entity. UI surfaces use this to offer remediation
/// (e.g. prune stale favorites/recents) instead of treating it as a generic
/// load failure.
class ContentNotFoundException implements Exception {
  final String kind;
  final String id;

  const ContentNotFoundException({required this.kind, required this.id});

  @override
  String toString() => 'Unknown $kind: $id';
}
