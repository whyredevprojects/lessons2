import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'data_store.dart';

/// The folder's name is also where each app keeps it out of the device's
/// backup (Android's `backup_rules.xml`, iOS's `AppDelegate.swift`): Android
/// backs nothing up, the listener's own things too, once an app has over
/// 25 MB.
Future<DataStore?> openStore() async => FolderStore(
  Directory('${(await getApplicationSupportDirectory()).path}/app_data'),
);

class FolderStore implements DataStore {
  FolderStore(this.folder);

  final Directory folder;

  File _manifest(DataSlot slot) => File('${folder.path}/${slot.name}.json');
  File _file(String sha256) => File('${folder.path}/files/$sha256');

  @override
  Future<String?> manifest(DataSlot slot) async {
    try {
      return await _manifest(slot).readAsString();
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<void> setManifest(DataSlot slot, String? text) async {
    final file = _manifest(slot);
    if (text != null) {
      await _whole(file, (part) => part.writeAsString(text, flush: true));
    } else if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<bool> has(String sha256) => _file(sha256).exists();

  @override
  Future<Uint8List?> read(String sha256) async {
    try {
      return await _file(sha256).readAsBytes();
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<void> write(String sha256, Uint8List bytes) =>
      _whole(_file(sha256), (part) => part.writeAsBytes(bytes, flush: true));

  @override
  Future<void> delete(String sha256) => _file(sha256).delete();

  /// A file is given its name once all of it is written.
  Future<void> _whole(File file, Future<File> Function(File) write) async {
    try {
      await file.parent.create(recursive: true);
      final part = await write(File('${file.path}.part'));
      await part.rename(file.path);
    } on FileSystemException catch (e) {
      // ENOSPC and EDQUOT, and Windows' disk full.
      if (const {28, 69, 122, 112}.contains(e.osError?.errorCode)) {
        throw const NoRoomException();
      }
      rethrow;
    }
  }

  @override
  Future<void> keepOnly(Set<String> hashes) async {
    final files = Directory('${folder.path}/files');
    if (!await files.exists()) return;
    await for (final f in files.list()) {
      if (!hashes.contains(f.uri.pathSegments.last)) await f.delete();
    }
  }
}
