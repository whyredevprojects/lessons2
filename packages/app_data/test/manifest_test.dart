import 'package:app_data/app_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DataBuild parse(String text) =>
      parseDataManifest(text, schema: '1', folder: 'v1');

  test('says where each file is', () {
    final build = parse(
      '{"schema":"1","build":"b","more":0,'
      '"files":[{"path":"notes/a.json","bytes":3,"sha256":"abc"}]}',
    );
    expect(build.id, 'b');
    final file = build.files['notes/a.json']!;
    expect(file.address, 'v1/files/abc.json.gz');
    expect(file.bytes, 3);
    expect(file.sha256, 'abc');
  });

  test('reads nothing else', () {
    for (final text in [
      '<html>Sign in to the Wi-Fi</html>',
      '[]',
      '{"schema":"2","build":"b","files":[]}',
      '{"schema":"1","build":"b","files":[{"path":"a"}]}',
      '{"schema":"1","build":"b","files":["a"]}',
    ]) {
      expect(() => parse(text), throwsFormatException, reason: text);
    }
  });
}
