import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/src/reader/reader_colors.dart';
import 'package:text_shell/src/reader/reading_options.dart';
import 'package:text_shell/text_shell.dart';

/// What [ReadingOptions] reported.
typedef _Got = ({
  List<double> sizes,
  List<AppearanceMode> modes,
  List<bool> headings,
});

void main() {
  group('ReadingOptions', () {
    Future<_Got> pump(
      WidgetTester tester, {
      double scale = 1.0,
      AppearanceMode appearance = AppearanceMode.system,
      bool? headings,
    }) async {
      final sizes = <double>[];
      final modes = <AppearanceMode>[];
      final shown = <bool>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReadingOptions(
              fontScale: scale,
              onFontScale: sizes.add,
              appearance: appearance,
              onAppearance: modes.add,
              showSectionHeadings: headings,
              onShowSectionHeadings: shown.add,
            ),
          ),
        ),
      );
      return (sizes: sizes, modes: modes, headings: shown);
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

    testWidgets('no headings switch when the book has none', (tester) async {
      await pump(tester);
      expect(find.byKey(const ValueKey('reading-headings')), findsNothing);
      expect(find.text('Section headings'), findsNothing);
    });

    testWidgets('the headings switch shows the value and reports a toggle', (
      tester,
    ) async {
      var got = await pump(tester, headings: true);
      final tile = find.byKey(const ValueKey('reading-headings'));
      expect(tile, findsOneWidget);
      expect(find.text('Section headings'), findsOneWidget);
      expect(tester.widget<SwitchListTile>(tile).value, isTrue);
      await tester.tap(tile);
      expect(got.headings, [false]);

      got = await pump(tester, headings: false);
      expect(tester.widget<SwitchListTile>(tile).value, isFalse);
      await tester.tap(tile);
      expect(got.headings, [true]);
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
