import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/src/reader/reader_colors.dart';
import 'package:text_shell/src/reader/reading_options.dart';
import 'package:text_shell/text_shell.dart';

/// What [ReadingOptions] reported.
typedef _Got = ({List<double> sizes, List<AppearanceMode> modes});

void main() {
  group('ReadingOptions', () {
    Future<_Got> pump(
      WidgetTester tester, {
      double scale = 1.0,
      AppearanceMode appearance = AppearanceMode.system,
      List<Widget> extra = const [],
    }) async {
      final sizes = <double>[];
      final modes = <AppearanceMode>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReadingOptions(
              fontScale: scale,
              onFontScale: sizes.add,
              appearance: appearance,
              onAppearance: modes.add,
              extra: extra,
            ),
          ),
        ),
      );
      return (sizes: sizes, modes: modes);
    }

    IconButton button(WidgetTester tester, String tooltip) =>
        tester.widget<IconButton>(
          find.ancestor(
            of: find.byTooltip(tooltip),
            matching: find.byType(IconButton),
          ),
        );

    testWidgets('steps the size by a tenth and shows it', (tester) async {
      final got = await pump(tester);
      expect(find.text('100%'), findsOneWidget);
      await tester.tap(find.byTooltip('Larger text'));
      expect(got.sizes, [1.1]);
    });

    testWidgets('steps do not drift', (tester) async {
      final got = await pump(tester, scale: 0.9);
      await tester.tap(find.byTooltip('Smaller text'));
      expect(got.sizes.single, 0.8);
    });

    testWidgets('stops at the smallest and largest size', (tester) async {
      await pump(tester, scale: 0.7);
      expect(button(tester, 'Smaller text').onPressed, isNull);
      expect(button(tester, 'Larger text').onPressed, isNotNull);
      await pump(tester, scale: 2.0);
      expect(button(tester, 'Larger text').onPressed, isNull);
      expect(button(tester, 'Smaller text').onPressed, isNotNull);
    });

    testWidgets('offers four looks and reports the one tapped', (tester) async {
      final got = await pump(tester);
      for (final name in ['Auto', 'Light', 'Paper', 'Dark']) {
        expect(find.text(name), findsOneWidget);
      }
      await tester.tap(find.byKey(const ValueKey('appearance-paper')));
      expect(got.modes, [AppearanceMode.paper]);
    });

    testWidgets('extra rows follow the look, in order', (tester) async {
      await pump(
        tester,
        extra: const [
          Text('first row', key: ValueKey('row-1')),
          Text('second row', key: ValueKey('row-2')),
        ],
      );
      double top(String key) => tester.getTopLeft(find.byKey(ValueKey(key))).dy;
      expect(top('appearance-dark'), lessThan(top('row-1')));
      expect(top('row-1'), lessThan(top('row-2')));
    });

    testWidgets('the chosen look is selected for assistive tech', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, appearance: AppearanceMode.dark);
      expect(find.bySemanticsLabel('Dark theme'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Dark theme')),
        matchesSemantics(
          label: 'Dark theme',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(
          find.bySemanticsLabel('Auto theme, follows the device'),
        ),
        matchesSemantics(
          label: 'Auto theme, follows the device',
          isButton: true,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });
  });

  group('ReadingOptionsButton', () {
    testWidgets('on a short phone, rows taller than the sheet scroll '
        'rather than overflow', (tester) async {
      tester.view.physicalSize = const Size(400, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ReadingOptionsButton(
                optionsBuilder: (_) => ReadingOptions(
                  fontScale: 1,
                  onFontScale: (_) {},
                  appearance: AppearanceMode.system,
                  onAppearance: (_) {},
                  extra: [
                    for (var i = 0; i < 6; i++)
                      SizedBox(
                        key: ValueKey('row-$i'),
                        height: 80,
                        child: Text('row $i'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('reader-options')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final last = find.byKey(const ValueKey('row-5'));
      await tester.scrollUntilVisible(
        last,
        100,
        scrollable: find.byType(Scrollable).last,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getBottomLeft(last).dy,
        lessThanOrEqualTo(tester.view.physicalSize.height),
      );
    });
  });

  group('ReadingOptionsButton popover', () {
    testWidgets('on a tablet, a long subtitle wraps instead of widening the '
        'popover past the screen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              actions: [
                ReadingOptionsButton(
                  optionsBuilder: (_) => ReadingOptions(
                    fontScale: 1,
                    onFontScale: (_) {},
                    appearance: AppearanceMode.system,
                    onAppearance: (_) {},
                    extra: [
                      SwitchListTile(
                        key: const ValueKey('long'),
                        title: const Text('Study guide view'),
                        subtitle: Text('A long subtitle ' * 30),
                        value: true,
                        onChanged: (_) {},
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('reader-options')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final width = tester.view.physicalSize.width;
      final row = tester.getRect(find.byKey(const ValueKey('long')));
      expect(row.width, lessThanOrEqualTo(ReadingOptionsButton.popoverWidth));
      expect(row.left, greaterThanOrEqualTo(0));
      expect(row.right, lessThanOrEqualTo(width));
      for (final key in ['reading-larger', 'appearance-dark']) {
        final r = tester.getRect(find.byKey(ValueKey(key)));
        expect(r.right, lessThanOrEqualTo(width), reason: key);
      }
      final toggle = tester.getRect(find.byType(Switch));
      expect(toggle.right, lessThanOrEqualTo(width));
    });
  });

  group('textShellThemes', () {
    test('system: light, with dark for the device to switch to', () {
      final t = textShellThemes(AppearanceMode.system);
      expect(t.theme.brightness, Brightness.light);
      expect(t.darkTheme?.brightness, Brightness.dark);
      expect(t.themeMode, ThemeMode.system);
    });

    test('paper: the warm page, always light', () {
      final t = textShellThemes(AppearanceMode.paper);
      expect(t.theme.colorScheme.surface, const Color(0xFFF6F0E3));
      expect(t.darkTheme, isNull);
      expect(t.themeMode, ThemeMode.light);
    });

    test('dark: always dark, on grey rather than black', () {
      final t = textShellThemes(AppearanceMode.dark);
      expect(t.themeMode, ThemeMode.dark);
      expect(t.theme.brightness, Brightness.dark);
      expect(t.theme.colorScheme.surface, isNot(const Color(0xFF000000)));
    });

    test('every theme carries the reader colours', () {
      for (final p in TextShellPalette.values) {
        expect(textShellTheme(p).extension<ReaderColors>(), isNotNull);
      }
    });

    test('light keeps the site accent', () {
      final c = textShellTheme(TextShellPalette.light)
          .extension<ReaderColors>()!;
      expect(c.followBar, readerAccent);
    });

    test('a marked line stays distinct from the followed line', () {
      for (final p in TextShellPalette.values) {
        final c = textShellTheme(p).extension<ReaderColors>()!;
        expect(c.markedFill, isNot(c.followFill), reason: p.name);
      }
    });
  });

  group('ReaderColors', () {
    test('lerp ends at its endpoints', () {
      final a = textShellTheme(TextShellPalette.light)
          .extension<ReaderColors>()!;
      final b = textShellTheme(TextShellPalette.paper)
          .extension<ReaderColors>()!;
      expect(a.lerp(b, 0).followFill, a.followFill);
      expect(a.lerp(b, 1).followFill, b.followFill);
      expect(a.lerp(b, 1).toolbar, b.toolbar);
    });

    testWidgets('a theme without them falls back by brightness', (
      tester,
    ) async {
      late ReaderColors light, dark;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              light = ReaderColors.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          home: Builder(
            builder: (context) {
              dark = ReaderColors.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      // The theme change animates; read the settled theme.
      await tester.pumpAndSettle();
      expect(light.followBar, readerAccent);
      expect(dark.followBar, isNot(readerAccent));
    });
  });
}
