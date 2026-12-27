import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';

void main() {
  testWidgets("the device's language, as it changes, until one is chosen", (
    tester,
  ) async {
    final device = tester.platformDispatcher
      ..localesTestValue = const [Locale('fr'), Locale('en')];
    addTearDown(device.clearLocalesTestValue);
    final container = ProviderContainer(
      overrides: [
        userStateDataSourceProvider.overrideWithValue(
          FakeUserStateDataSource(),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(interfaceWordsProvider, (_, _) {});
    InterfaceLanguage now() => container.read(interfaceLanguageProvider);

    expect(now(), InterfaceLanguage.hebrew);
    expect(container.read(interfaceWordsProvider).isHebrew, isTrue);
    device.localesTestValue = const [Locale('en', 'GB')];
    expect(now(), InterfaceLanguage.english);

    final settings = container.read(appSettingsProvider.notifier);
    await settings.setLanguage(InterfaceLanguage.hebrew);
    await tester.pump();
    expect(now(), InterfaceLanguage.hebrew);
    await settings.setLanguage(null);
    await tester.pump();
    expect(now(), InterfaceLanguage.english);
  });
}
