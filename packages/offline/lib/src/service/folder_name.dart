/// A name to show for an Android folder picked through the Storage Access
/// Framework: the path inside its tree URI's document id
/// (`…/tree/primary%3AMusic%2FClasses` → `Music/Classes`).
String contentFolderName(Uri uri) {
  final segments = uri.pathSegments;
  final i = segments.indexOf('tree');
  final docId = i >= 0 && i + 1 < segments.length
      ? segments[i + 1]
      : (segments.isEmpty ? '' : segments.last);
  final colon = docId.indexOf(':');
  final path = colon >= 0 ? docId.substring(colon + 1) : docId;
  return path.isEmpty ? 'Device storage' : path;
}
