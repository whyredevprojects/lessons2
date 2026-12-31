import 'dart:io';

import 'package:app_shell/app_shell.dart';
import 'package:data_models/data_models.dart';
import 'package:emunas/src/emunas_links.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';

import 'support/sample_catalog.dart';

void main() {
  // Each class is 10 minutes.
  final links = EmunasLinks(
    sampleCatalog([
      sampleGroup('purim', [
        sampleClass('p1'),
        sampleGroup('s', kind: EmunasGroupKind.parts, [
          sampleClass('s-part-1', shiurId: 's', part: (number: 1, of: 2)),
          sampleClass('s-part-2', shiurId: 's', part: (number: 2, of: 2)),
        ]),
        // Its first part can't be played, so the catalog leaves it out.
        sampleGroup('m', kind: EmunasGroupKind.parts, [
          sampleClass('m-part-2', shiurId: 'm', part: (number: 2, of: 2)),
        ]),
      ]),
    ]),
  );
  const base = 'https://library.emunas.com';
  String of(String id, [AppLocalizations? words]) =>
      '${links.of(id, words ?? englishWords)}';
  LinkedClass? read(String link) => links.read(Uri.parse(link));

  test("a class's link is its page in the interface's language", () {
    expect(of('p1'), '$base/en/shiur/p1/');
    expect(
      of('p1', lookupAppLocalizations(InterfaceLanguage.hebrew.locale)),
      '$base/he/shiur/p1/',
    );
    for (final link in ['en/shiur/p1/', 'yi/shiur/p1', 'he/shiur/p1/#t=0']) {
      expect(
        read('$base/$link'),
        const LinkedClass(UserTarget.lecture('p1')),
        reason: link,
      );
    }
  });

  test('a part is where it begins in the whole class', () {
    expect(of('s-part-1'), '$base/en/shiur/s/');
    expect(of('s-part-2'), '$base/en/shiur/s/#t=600');
    expect(
      read('$base/en/shiur/s/#t=600'),
      const LinkedClass(UserTarget.lecture('s-part-2')),
    );
    expect(
      read('$base/en/shiur/s/#t=675.4'),
      const LinkedClass(
        UserTarget.lecture('s-part-2'),
        at: Duration(milliseconds: 75400),
      ),
    );
    expect(
      read('$base/en/shiur/s/#t=90'),
      const LinkedClass(
        UserTarget.lecture('s-part-1'),
        at: Duration(seconds: 90),
      ),
    );
  });

  test('the whole of a class in parts is the list of them', () {
    expect(
      read('$base/en/shiur/s/'),
      const LinkedClass(UserTarget.series('s')),
    );
  });

  test('where a part begins is not guessed', () {
    expect(of('m-part-2'), '$base/en/shiur/m/');
    expect(
      read('$base/en/shiur/m/#t=700'),
      const LinkedClass(UserTarget.series('m')),
    );
  });

  test('a class that is not in the app', () {
    expect(of('new-part-2'), '$base/en/shiur/new/');
    expect(
      read('$base/en/shiur/new/#t=5'),
      const LinkedClass(UserTarget.lecture('new'), at: Duration(seconds: 5)),
    );
  });

  test('other addresses are not classes', () {
    for (final link in [
      '$base/en/',
      '$base/en/shiur/',
      '$base/en/series/s/',
      'https://analyze.emunas.com/en/shiur/p1/',
    ]) {
      expect(read(link), isNull, reason: link);
    }
  });

  test('the phones are told of the same address', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:host="${EmunasLinks.host}"'));
    expect(
      File('ios/Runner/Runner.entitlements').readAsStringSync(),
      contains('<string>applinks:${EmunasLinks.host}</string>'),
    );
  });
}
