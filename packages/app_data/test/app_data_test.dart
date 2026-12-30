import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:app_data/app_data.dart';
import 'package:app_data/src/data_store_io.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A server with one build at a time.
class Server {
  Server(this.files);

  Map<String, String> files;
  var online = true;
  final asked = <String>[];

  /// Called before each answer.
  void Function(String path)? on;

  String _hash(String s) => sha256.convert(utf8.encode(s)).toString();

  String get manifest => jsonEncode({
    'id': _hash(jsonEncode(files)),
    'files': {
      for (final f in files.entries)
        f.key: [_hash(f.value), utf8.encode(f.value).length],
    },
  });

  late final client = MockClient((request) async {
    final path = request.url.path.substring(1);
    on?.call(path);
    if (!online) throw http.ClientException('no connection');
    asked.add(path);
    if (path == 'manifest') return http.Response(manifest, 200);
    for (final s in files.values) {
      if (_hash(s) == path) return http.Response(s, 200);
    }
    return http.Response('', 404);
  });
}

void main() {
  late Directory folder;
  late Server server;
  late StreamController<void> connected;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('app_data');
    server = Server({'a': 'first 1', 'b': 'rest 1', 'c': 'same'});
    connected = StreamController.broadcast();
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<String> read(LoadFile load) async {
    final text = utf8.decode(await load('a'));
    if (!text.startsWith('first')) throw FormatException(text);
    return text;
  }

  AppData<String> start({
    Duration pause = Duration.zero,
    bool browser = false,
  }) => AppData(
    DataSource(
      server: Uri.parse('https://data.test'),
      manifest: 'manifest',
      parse: (text) {
        final json = jsonDecode(text) as Map<String, dynamic>;
        return DataBuild(
          id: json['id'] as String,
          files: {
            for (final f in (json['files'] as Map<String, dynamic>).entries)
              f.key: DataFile(
                address: (f.value as List)[0] as String,
                sha256: (f.value as List)[0] as String,
                bytes: (f.value as List)[1] as int,
              ),
          },
        );
      },
      first: const {'a'},
      read: read,
    ),
    store: browser ? null : FolderStore(folder),
    client: server.client,
    connected: () => connected.stream,
    pause: (_) => pause,
  );

  Future<String> text(AppData<String> data, String path) async =>
      utf8.decode(await data.load(path));

  test('downloads what it opens with, then the rest, once', () async {
    final data = start();
    expect(await data.open(), isNull);
    expect(await data.download(), 'first 1');
    expect(server.asked, hasLength(2));
    await data.keepUpToDate();
    expect(data.progress.value.total, 0);

    server.online = false;
    final again = start();
    expect(await again.open(), 'first 1');
    expect(await text(again, 'b'), 'rest 1');
  });

  test('without a connection it says so, and goes on when there is', () async {
    server.online = false;
    final data = start(pause: const Duration(hours: 1));
    final done = data.download();
    while (data.progress.value.trouble == null) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(data.progress.value.trouble, DataTrouble.offline);
    server.online = true;
    connected.add(null);
    expect(await done, 'first 1');
    expect(data.progress.value.trouble, isNull);
  });

  test('a newer build is opened the next time, whole', () async {
    final data = start();
    await data.download();
    await data.keepUpToDate();

    server
      ..files = {'a': 'first 2', 'b': 'rest 2', 'c': 'same'}
      ..asked.clear();
    final second = start();
    expect(await second.open(), 'first 1');
    await second.keepUpToDate();
    expect(server.asked, hasLength(3), reason: 'the manifest, a and b');
    expect(await text(second, 'b'), 'rest 1', reason: 'as it opened');

    server.online = false;
    final third = start();
    expect(await third.open(), 'first 2');
    expect(await text(third, 'b'), 'rest 2');
    expect(
      Directory('${folder.path}/files').listSync(),
      hasLength(3),
      reason: 'the old files are gone',
    );
  });

  test('a build that does not open is never used', () async {
    final data = start();
    await data.download();
    await data.keepUpToDate();
    server.files = {'a': 'broken', 'b': 'rest 2'};
    final second = start(pause: const Duration(hours: 1));
    await second.open();
    var tried = false;
    server.on = (path) => tried = path != 'manifest';
    unawaited(second.keepUpToDate());
    while (!tried) {
      await Future<void>.delayed(Duration.zero);
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(second.progress.value.trouble, isNull, reason: 'nothing is missed');
    expect(await start().open(), 'first 1');
  });

  test('a build that is replaced while it downloads', () async {
    final data = start();
    await data.download();
    // The rest of build 1 is gone from the server.
    server.files = {'a': 'first 2', 'b': 'rest 2', 'c': 'same'};
    await data.keepUpToDate();
    expect(await text(data, 'a'), 'first 1');
    final next = start();
    expect(await next.open(), 'first 2');
    expect(await text(next, 'b'), 'rest 2');
  });

  test('replaced between the manifest and a file', () async {
    var once = true;
    server.on = (path) {
      if (path != 'manifest' && once) {
        once = false;
        server.files = {'a': 'first 2'};
      }
    };
    expect(await start().download(), 'first 2');
  });

  test('a file asked for before it came is downloaded then', () async {
    final data = start();
    await data.download();
    expect(await text(data, 'b'), 'rest 1');
    server.online = false;
    expect(await text(data, 'b'), 'rest 1');
    await expectLater(data.load('c'), throwsA(isA<http.ClientException>()));
  });

  test('in a browser, only what is opened is fetched', () async {
    final data = start(browser: true);
    expect(await data.open(), isNull);
    expect(await data.download(), 'first 1');
    await data.keepUpToDate();
    expect(server.asked, hasLength(2));
    expect(await text(data, 'b'), 'rest 1');
    expect(server.asked, hasLength(3));
  });

  test('damaged data is downloaded again', () async {
    final data = start();
    await data.download();
    for (final f in Directory('${folder.path}/files').listSync()) {
      (f as File).writeAsBytesSync(Uint8List(3));
    }
    final again = start();
    expect(await again.open(), isNull);
    expect(await again.download(), 'first 1');
  });
}
