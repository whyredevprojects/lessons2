import 'dart:convert';
import 'dart:io';

/// Reads [path] (relative to `/data/v1/`) from the shaar_hayichud_snapshot
/// package the app bundles, straight from the package's files: the same
/// bytes `rootBundle.loadString(snapshotAsset(path))` returns in the app.
///
/// Finds the package through the workspace's `.dart_tool/package_config.json`
/// (`Isolate.resolvePackageUriSync` is unsupported under `flutter test`).
String readBundledSnapshot(String path) {
  final root = _packageRoot('shaar_hayichud_snapshot');
  return File.fromUri(root.resolve('data/v1/$path')).readAsStringSync();
}

Uri _packageRoot(String name) {
  for (var dir = Directory.current.absolute; ; dir = dir.parent) {
    final config = File('${dir.path}/.dart_tool/package_config.json');
    if (config.existsSync()) {
      final json =
          jsonDecode(config.readAsStringSync()) as Map<String, dynamic>;
      for (final entry
          in (json['packages'] as List).cast<Map<String, dynamic>>()) {
        if (entry['name'] == name) {
          final rootUri = Uri.parse(entry['rootUri'] as String);
          final resolved = config.uri.resolveUri(rootUri);
          return resolved.path.endsWith('/')
              ? resolved
              : resolved.replace(path: '${resolved.path}/');
        }
      }
      throw StateError('$name is not in ${config.path}');
    }
    if (dir.parent.path == dir.path) {
      throw StateError(
        'No .dart_tool/package_config.json above ${Directory.current.path}',
      );
    }
  }
}
