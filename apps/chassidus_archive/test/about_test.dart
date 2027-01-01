import 'package:app_shell/app_shell.dart' show EmailButton, PrivacyPolicyButton;
import 'package:chassidus_archive/src/archive_library.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/sample_archive.dart';

void main() {
  testWidgets('About has the sources and the privacy policy', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                showArchiveAbout(context, sampleCatalog(), const []),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Somewhere'), findsOneWidget);
    final button = find.byType(PrivacyPolicyButton);
    await tester.ensureVisible(button);
    expect(find.textContaining('/about/privacy'), findsOneWidget);
    expect(find.text('Feedback'), findsOneWidget);
    expect(
      tester.widget<EmailButton>(find.byType(EmailButton)).address,
      'admin@torahlearningtools.com',
    );
  });

  // By these names google_fonts finds them; without them it would fetch.
  testWidgets("the text's typeface is in the app", (tester) async {
    final assets = (await AssetManifest.loadFromAssetBundle(rootBundle))
        .listAssets();
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      expect(assets, contains('assets/fonts/FrankRuhlLibre-$weight.ttf'));
    }
  });
}
