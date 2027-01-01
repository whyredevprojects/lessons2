import 'package:app_shell/app_shell.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, String? contact) => tester.pumpWidget(
    ProviderScope(
      overrides: [
        libraryConfigProvider.overrideWithValue(
          LibraryConfig(contact: contact),
        ),
      ],
      child: const MaterialApp(
        localizationsDelegates: interfaceDelegates,
        home: Scaffold(body: MoreAiInterest()),
      ),
    ),
  );

  testWidgets('without an email app the address is copied', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      })
      ..setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        (call) async => false,
      );
    await pump(tester, 'us@example.org');
    await tester.tap(find.textContaining('us@example.org'));
    await tester.pumpAndSettle();
    expect(copied, 'us@example.org');
    expect(find.text(englishWords.emailCopied), findsOneWidget);
  });

  testWidgets('an app with no address asks nothing', (tester) async {
    await pump(tester, null);
    expect(find.text(englishWords.moreAiTitle), findsNothing);
  });
}
