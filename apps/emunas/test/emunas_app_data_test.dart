import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:app_data/app_data.dart';
// The app's store, in a folder of the test's.
// ignore: implementation_imports
import 'package:app_data/src/data_store_io.dart' show FolderStore;
import 'package:crypto/crypto.dart';
import 'package:emunas/src/emunas_app_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/package_root.dart';

/// The app's data served as `app-data.emunas.com` does, from the files of
/// `emunas_snapshot`, which are the same.
void main() {
  test('opens after two files, and then gets the notes', () async {
    final data = packageRoot('emunas_snapshot').resolve('data/v1/');
    const noted = 'notes/en-parsha-en-nch-01.json';
    final served = <String, Uint8List>{};
    final files = [
      for (final path in ['catalog.json', 'tanya-timings.json', noted])
        () {
          final bytes = File.fromUri(data.resolve('$path.gzip'))
              .readAsBytesSync();
          final hash = sha256.convert(bytes).toString();
          served['/v1/files/$hash.json.gz'] = bytes;
          return {'path': path, 'bytes': bytes.length, 'sha256': hash};
        }(),
    ];
    final asked = <String>[];
    final client = MockClient((request) async {
      expect(request.url.host, 'app-data.emunas.com');
      final path = request.url.path;
      asked.add(path);
      return path == '/v1/manifest.json'
          ? http.Response(
              jsonEncode({'schema': '1', 'build': 'b', 'files': files}),
              200,
            )
          : http.Response.bytes(served[path]!, 200);
    });

    final folder = Directory.systemTemp.createTempSync('emunas_app_data');
    addTearDown(() => folder.deleteSync(recursive: true));
    AppData<EmunasContents> app(http.Client client) =>
        AppData(emunasData, store: FolderStore(folder), client: client);

    final first = app(client);
    expect(await first.open(), isNull);
    final contents = await first.download();
    expect(contents.catalog.classes, isNotEmpty);
    expect(contents.timings.classes, isNotEmpty);
    expect(asked, hasLength(3));
    await first.keepUpToDate();

    final offline = app(MockClient((_) => throw http.ClientException('off')));
    expect(await offline.open(), isNotNull);
    final notes = await loadNotes(offline.load, 'en-parsha-en-nch-01');
    expect(notes.chapters, isNotEmpty);
  });
}
