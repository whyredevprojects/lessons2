import 'package:app_shell/app_shell.dart' show PrivacyPolicyButton;
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud/src/about.dart';

void main() {
  testWidgets('About links to the privacy policy', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: interfaceDelegates,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showShaarHayichudAbout(context),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final button = tester.widget<PrivacyPolicyButton>(
      find.byType(PrivacyPolicyButton),
    );
    expect(
      button.policy.toString(),
      'https://www.shaarhayichudresources.com/privacy/',
    );
    expect(
      find.textContaining('shaarhayichudresources.com/privacy'),
      findsOneWidget,
    );
  });
}
