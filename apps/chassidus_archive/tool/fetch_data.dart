// Puts the archive's data in .data, for the tests: what differs from what is
// there. With --staging, what the archive's staging branch made.
import 'dart:io';

import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:http/http.dart' as http;

Future<void> main(List<String> args) async {
  final server = args.contains('--staging')
      ? Uri.https('app-data-staging.shiurim.torahlearningtools.com')
      : archiveDataServer;
  final client = http.Client();
  final text = await client.read(server.resolve(manifestAddress));
  final missing = [
    for (final f in parseManifest(text).files.values)
      if (!File('.data/${fileAddress(f)}').existsSync()) fileAddress(f),
  ];
  final rest = missing.iterator;
  await Future.wait([
    for (var i = 0; i < 8; i++)
      () async {
        while (rest.moveNext()) {
          final address = rest.current;
          final bytes = await client.readBytes(server.resolve(address));
          final file = File('.data/$address.part');
          await file.create(recursive: true);
          await file.writeAsBytes(bytes);
          await file.rename('.data/$address');
        }
      }(),
  ]);
  await File('.data/manifest.json').writeAsString(text);
  client.close();
  stdout.writeln('${missing.length} files fetched from ${server.host}');
}
