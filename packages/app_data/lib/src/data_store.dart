import 'dart:typed_data';

import 'data_store_web.dart' if (dart.library.io) 'data_store_io.dart' as impl;

/// The files kept on the device, by their hash, and the manifests that say
/// which are in use.
abstract interface class DataStore {
  /// The app's store: a folder on a device; null in a browser, which keeps
  /// what it fetches itself.
  static Future<DataStore?> open() => impl.openStore();

  Future<String?> manifest(DataSlot slot);
  Future<void> setManifest(DataSlot slot, String? text);

  Future<bool> has(String sha256);

  /// Null when it isn't there.
  Future<Uint8List?> read(String sha256);

  /// All of it, or nothing.
  Future<void> write(String sha256, Uint8List bytes);

  Future<void> delete(String sha256);

  /// Deletes every file but [hashes].
  Future<void> keepOnly(Set<String> hashes);
}

enum DataSlot {
  /// The build the app opens with.
  current,

  /// The one it opens with next time.
  next,
}

/// The device has no room for a file.
class NoRoomException implements Exception {
  const NoRoomException();
}
