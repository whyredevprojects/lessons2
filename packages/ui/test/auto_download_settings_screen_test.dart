import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

void main() {
  Future<List<String>> pump(
    WidgetTester tester, {
    bool enabled = true,
    int count = 3,
  }) async {
    final events = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AutoDownloadSettingsScreen(
            enabled: enabled,
            lookAhead: 2,
            maxKept: 10,
            wifiOnly: true,
            autoDownloadCount: count,
            onEnabledChanged: (v) => events.add('enabled:$v'),
            onLookAheadChanged: (v) => events.add('ahead:$v'),
            onMaxKeptChanged: (v) => events.add('kept:$v'),
            onWifiOnlyChanged: (v) => events.add('wifi:$v'),
            onRemoveAll: () => events.add('remove'),
          ),
        ),
      ),
    );
    return events;
  }

  testWidgets('shows the settings and reports changes', (tester) async {
    final events = await pump(tester);
    expect(find.text('2 classes after the one you\'re playing'), findsOne);
    expect(find.text('10 classes; the oldest go first'), findsOne);
    expect(find.text('Remove automatic downloads (3)'), findsOne);

    await tester.tap(find.byKey(TestKeys.autoDownloadSwitch));
    await tester.tap(find.byKey(TestKeys.autoDownloadWifiOnly));
    await tester.tap(find.byKey(TestKeys.removeAutoDownloads));
    expect(events, ['enabled:false', 'wifi:false', 'remove']);
  });

  testWidgets('a slider reports once, when the drag ends', (tester) async {
    final events = await pump(tester);
    await tester.drag(
      find.byKey(TestKeys.autoDownloadLookAhead),
      const Offset(400, 0),
    );
    await tester.pump();
    expect(events, ['ahead:5']);
  });

  testWidgets('while off, the options are greyed but removing still works', (
    tester,
  ) async {
    final events = await pump(tester, enabled: false);
    final slider = tester.widget<Slider>(
      find.byKey(TestKeys.autoDownloadMaxKept),
    );
    expect(slider.onChanged, isNull);
    final wifi = tester.widget<SwitchListTile>(
      find.byKey(TestKeys.autoDownloadWifiOnly),
    );
    expect(wifi.onChanged, isNull);
    await tester.tap(find.byKey(TestKeys.removeAutoDownloads));
    expect(events, ['remove']);
  });

  testWidgets('nothing to remove disables the button', (tester) async {
    await pump(tester, count: 0);
    final button = tester.widget<ButtonStyleButton>(
      find.byKey(TestKeys.removeAutoDownloads),
    );
    expect(button.onPressed, isNull);
  });
}
