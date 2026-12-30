import 'dart:io';
import 'dart:typed_data';

import 'package:chassidus_archive/src/archive_data.dart';

/// A file of the whole archive, which `dart run tool/fetch_data.dart` puts in
/// `.data`: what the shape of the real data can break is tested on it.
Uint8List realFile(String path) =>
    File('.data/${_build.files[path]!.address}').readAsBytesSync();

final _build = () {
  final manifest = File('.data/manifest.json');
  if (!manifest.existsSync()) {
    throw StateError(
      'The data is not here. In apps/chassidus_archive, run '
      '`dart run tool/fetch_data.dart` (README, "The data").',
    );
  }
  return archiveBuild(manifest.readAsStringSync());
}();
