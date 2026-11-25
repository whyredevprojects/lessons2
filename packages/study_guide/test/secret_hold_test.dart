import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_guide/study_guide.dart';

void main() {
  late int held;
  late bool value;

  /// A switch row wrapped in [SecretHold], or not ([show] false).
  Future<void> pump(WidgetTester tester, {bool show = true}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              final row = SwitchListTile(
                key: const ValueKey('row'),
                title: const Text('Row'),
                value: value,
                onChanged: (v) => setState(() => value = v),
              );
              if (!show) return row;
              return SecretHold(onHeld: () => held++, child: row);
            },
          ),
        ),
      ),
    );
  }

  setUp(() {
    held = 0;
    value = false;
  });

  final row = find.byKey(const ValueKey('row'));

  testWidgets('held 20 s: fires once, at 20 s, not before; the switch '
      'doesn\'t toggle', (tester) async {
    await pump(tester);
    final g = await tester.startGesture(tester.getCenter(row));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 18));
    expect(held, 0);
    await tester.pump(const Duration(milliseconds: 999));
    expect(held, 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(held, 1);
    await tester.pump(const Duration(seconds: 30));
    await g.up();
    await tester.pumpAndSettle();
    expect(held, 1);
    expect(value, isFalse);
  });

  testWidgets('let go at 10 s: nothing, and the switch doesn\'t toggle', (
    tester,
  ) async {
    await pump(tester);
    final g = await tester.startGesture(tester.getCenter(row));
    await tester.pump(const Duration(seconds: 10));
    await g.up();
    await tester.pump(const Duration(seconds: 30));
    expect(held, 0);
    expect(value, isFalse);
  });

  testWidgets('a quick tap still toggles the switch', (tester) async {
    await pump(tester);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(value, isTrue);
    expect(held, 0);
  });

  testWidgets('removed mid-hold: nothing fires', (tester) async {
    await pump(tester);
    final g = await tester.startGesture(tester.getCenter(row));
    await tester.pump(const Duration(seconds: 5));
    await pump(tester, show: false);
    await tester.pump(const Duration(seconds: 30));
    await g.up();
    expect(held, 0);
  });

  testWidgets('adds nothing to the semantics tree', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    final withHold = tester.getSemantics(row);
    expect(
      withHold.getSemanticsData().hasAction(SemanticsAction.longPress),
      isFalse,
    );
    handle.dispose();
  });
}
