import 'dart:convert';
import 'dart:io';

/// Where the workspace's package config has [name]
/// (`Isolate.resolvePackageUri` is unsupported under `flutter test`).
Uri packageRoot(String name) {
  final config = File('../../.dart_tool/package_config.json').absolute;
  final json = jsonDecode(config.readAsStringSync()) as Map<String, dynamic>;
  final package = (json['packages'] as List)
      .cast<Map<String, dynamic>>()
      .singleWhere((p) => p['name'] == name);
  return config.uri.resolve('${package['rootUri']}/');
}
