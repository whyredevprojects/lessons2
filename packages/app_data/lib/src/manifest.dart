import 'dart:convert';

import 'build.dart';

/// Reads the manifest that our data servers write: `schema`, the id of the
/// `build`, and the `path`, size in `bytes` and `sha256` of each of the
/// `files`. The server has them in [folder] as `files/<sha256>.json.gz`.
///
/// Throws a [FormatException] on anything else, a newer [schema] too.
DataBuild parseDataManifest(
  String text, {
  required String schema,
  required String folder,
}) {
  try {
    if (jsonDecode(text)
        case {
          'schema': final String found,
          'build': final String id,
          'files': final List<Object?> files,
        }
        when found == schema) {
      return DataBuild(
        id: id,
        files: {
          for (final f in files.cast<Map<String, Object?>>())
            f['path']! as String: DataFile(
              address: '$folder/files/${f['sha256']! as String}.json.gz',
              bytes: f['bytes']! as int,
              sha256: f['sha256']! as String,
            ),
        },
      );
    }
  } on TypeError catch (e) {
    throw FormatException('Malformed manifest: $e');
  }
  throw FormatException('Not a manifest of schema $schema');
}
