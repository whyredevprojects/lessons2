// ignore_for_file: avoid_print
import 'dart:io';

import 'package:shaar_hayichud/src/data_txt_parser.dart';

Future<void> main() async {
  final dataFile = File('assets/data.txt');
  final rawLines = await dataFile.readAsLines();

  final tasks = <Future<void> Function()>[];
  final parser = DataTxtParser();

  final (_, lines) = parser.parse(
    rawLines,
    onLecture: (lecture, lines, index) {
      if (lecture.durationSeconds != 0) return;

      final url = lecture.representations.first.url;
      final filename = Uri.decodeFull(url.split('/').last);
      final destFile = File('build/media/$filename');

      tasks.add(() async {
        if (!destFile.existsSync()) {
          destFile.parent.createSync(recursive: true);
          final client = HttpClient();
          try {
            final req = await client.getUrl(Uri.parse(url));
            final resp = await req.close();
            await resp.pipe(destFile.openWrite());
          } finally {
            client.close();
          }
          print('Downloaded: $filename');
        }

        final result = await Process.run('ffprobe', [
          '-v',
          'error',
          '-show_entries',
          'format=duration',
          '-of',
          'default=noprint_wrappers=1:nokey=1',
          destFile.path,
        ]);

        final durationStr = (result.stdout as String).trim();
        final duration = double.tryParse(durationStr);
        if (duration != null) {
          lines[index] = '${lines[index]}:$duration';
          print('Set duration $duration for $filename');
        } else {
          print(
            'Warning: could not parse duration for $filename: $durationStr',
          );
        }
      });
    },
  );

  const batchSize = 20;
  for (var i = 0; i < tasks.length; i += batchSize) {
    final batch = tasks.skip(i).take(batchSize);
    await Future.wait(batch.map((t) => t()));
  }

  await dataFile.writeAsString(lines.join('\n'));
  print('Done. data.txt updated.');
}
