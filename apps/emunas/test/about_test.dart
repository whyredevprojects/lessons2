import 'package:app_shell/app_shell.dart' show PrivacyPolicyButton;
import 'package:emunas/src/emunas_library.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _Launcher extends UrlLauncherPlatform {
  _Launcher({this.browser = true});

  final bool browser;
  final opened = <String>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    if (!browser) throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
    opened.add(url);
    return true;
  }
}

void main() {
  Future<void> openPolicy(WidgetTester tester, _Launcher launcher) async {
    UrlLauncherPlatform.instance = launcher;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showEmunasAbout(context),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(PrivacyPolicyButton));
    await tester.tap(find.byType(PrivacyPolicyButton));
    await tester.pumpAndSettle();
  }

  testWidgets('About links to the privacy policy', (tester) async {
    final launcher = _Launcher();
    await openPolicy(tester, launcher);
    expect(launcher.opened, ['https://emunas.com/privacy/']);
  });

  testWidgets('without a browser the address can still be read', (
    tester,
  ) async {
    await openPolicy(tester, _Launcher(browser: false));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('emunas.com/privacy'), findsOneWidget);
  });

  // By these names google_fonts finds them; without them it would fetch.
  testWidgets("the Tanya's typeface is in the app", (tester) async {
    final assets = (await AssetManifest.loadFromAssetBundle(rootBundle))
        .listAssets();
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      expect(assets, contains('assets/fonts/FrankRuhlLibre-$weight.ttf'));
    }
  });
}
