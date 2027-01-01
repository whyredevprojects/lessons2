import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud/src/archive_app.dart';

void main() {
  const live =
      '{"ios": "https://apps.apple.com/app/id1", "android": null, '
      '"web": "http://not.secure"}';

  test('each platform has its own link, and none without one', () {
    final links = ArchiveAppLinks.tryParse(live)!;
    try {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(links.here, Uri.parse('https://apps.apple.com/app/id1'));
      expect(ArchiveAppLinks.bundled.here, isNull);
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(links.here, isNull);
      expect(
        ArchiveAppLinks.bundled.here.toString(),
        'https://play.google.com/store/apps/details'
        '?id=com.torahlearningtools.archive',
      );
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
    expect(links.web, isNull);
    expect(ArchiveAppLinks.tryParse('<html>'), isNull);
    expect(ArchiveAppLinks.tryParse('[]'), isNull);
  });

  test("the site's file is used from the next launch on", () async {
    final dir = await Directory.systemTemp.createTemp();
    Hive.init(dir.path);
    addTearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });
    final box = await Hive.openBox<String>('archive_app');
    ArchiveAppLinksLoader serving(String body, [int status = 200]) =>
        ArchiveAppLinksLoader(
          box,
          client: MockClient((_) async => http.Response(body, status)),
        );

    for (final bad in [serving(live, 404), serving('<html>')]) {
      await bad.refresh();
      expect(bad.load(), same(ArchiveAppLinks.bundled));
    }
    final loader = serving(live);
    await loader.refresh();
    expect(loader.load().ios, Uri.parse('https://apps.apple.com/app/id1'));
    expect(loader.load().android, isNull);
    // A bad answer later keeps the last good one.
    await serving('<html>').refresh();
    expect(loader.load().ios, isNotNull);
  });

  for (final language in InterfaceLanguage.values) {
    testWidgets('the banner fits a narrow phone with large text in '
        '${language.name}', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: language.locale,
          supportedLocales: [
            for (final l in InterfaceLanguage.values) l.locale,
          ],
          localizationsDelegates: interfaceDelegates,
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: 2,
            child: Scaffold(
              body: ListView(
                children: [
                  ArchiveAppBanner(page: ArchiveAppLinks.bundled.web!),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.textContaining('Chassidus Archive'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
