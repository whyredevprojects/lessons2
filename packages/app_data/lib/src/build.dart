import 'dart:typed_data';

/// Reads a file of the data, unpacked by whoever asks, by its path.
typedef LoadFile = Future<Uint8List> Function(String path);

/// One build of the data: files that fit together.
class DataBuild {
  const DataBuild({required this.id, required this.files});

  /// Two builds with one id hold the same.
  final String id;

  /// By path.
  final Map<String, DataFile> files;
}

class DataFile {
  const DataFile({
    required this.address,
    required this.bytes,
    required this.sha256,
  });

  /// Where the server has it, from the server's root. What is at an address
  /// never changes.
  final String address;
  final int bytes;

  /// Of the file as it is served.
  final String sha256;
}

/// Where an app's data is, and how to read it.
class DataSource<T> {
  const DataSource({
    required this.server,
    required this.manifest,
    required this.parse,
    required this.first,
    required this.read,
  });

  final Uri server;

  /// The address of the manifest of the newest build, from the server's root.
  final String manifest;

  /// The build a manifest is of. Throws on anything else, such as the sign-in
  /// page of a Wi-Fi network.
  final DataBuild Function(String text) parse;

  /// The paths of the files without which the app can't open. The others come
  /// while it is in use.
  final Set<String> first;

  /// What the app opens with, from the [first] files. Throws when it can't
  /// read them: that build is then never used.
  final Future<T> Function(LoadFile load) read;
}
