import 'dart:io';

import 'package:app_shell/app_shell.dart';
import 'package:chassidus_archive/src/archive_links.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';

void main() {
  const links = ArchiveLinks();
  LinkedClass? read(String link) => links.read(Uri.parse(link));
  const base = 'https://archive.shiurim.torahlearningtools.com';

  test("a class's link is its page on the website, and opens it here", () {
    for (final id in ['5411', '1003412', 'z-88', 'g/1']) {
      final link = links.of(id, englishWords);
      expect(links.read(link), LinkedClass(UserTarget.lecture(id)));
    }
    expect('${links.of('5411', englishWords)}', '$base/r/5411');
  });

  test('the times that the website reads', () {
    for (final (t, seconds) in [
      ('754', 754),
      ('754.8', 754),
      ('12:34', 754),
      ('1:02:03', 3723),
      ('0', null),
      ('12:', null),
      ('x', null),
    ]) {
      expect(read('$base/r/5411?t=$t')?.at?.inSeconds, seconds, reason: t);
    }
    expect(read('$base/r/5411?fbclid=a&t=90')?.at?.inSeconds, 90);
  });

  test('other addresses are not classes', () {
    for (final link in [
      '$base/',
      '$base/r/',
      '$base/r/5411/x',
      '$base/speakers/8',
      'http://archive.shiurim.torahlearningtools.com/r/5411',
      'https://torahlearningtools.com/r/5411',
    ]) {
      expect(read(link), isNull, reason: link);
    }
  });

  test('the phones are told of the same address', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:host="${ArchiveLinks.host}"'));
    expect(
      File('ios/Runner/Runner.entitlements').readAsStringSync(),
      contains('<string>applinks:${ArchiveLinks.host}</string>'),
    );
  });
}
