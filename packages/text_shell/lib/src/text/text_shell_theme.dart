import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../reader/reader_colors.dart';
import 'fonts.dart';

/// The shell's three palettes. [AppearanceMode.system] picks [light] or
/// [dark] by the device; [paper] is only ever chosen.
enum TextShellPalette { light, dark, paper }

/// The app's theme in [palette]: the interface typeface
/// ([textShellTextTheme]) and the reader's colours ([ReaderColors]) on top
/// of a Material 3 scheme.
ThemeData textShellTheme(TextShellPalette palette) =>
    _cache[palette] ??= _build(palette);

final _cache = <TextShellPalette, ThemeData>{};

/// The `MaterialApp` theme arguments for [mode].
({ThemeData theme, ThemeData? darkTheme, ThemeMode themeMode}) textShellThemes(
  AppearanceMode mode,
) => switch (mode) {
  AppearanceMode.system => (
    theme: textShellTheme(TextShellPalette.light),
    darkTheme: textShellTheme(TextShellPalette.dark),
    themeMode: ThemeMode.system,
  ),
  AppearanceMode.light => (
    theme: textShellTheme(TextShellPalette.light),
    darkTheme: null,
    themeMode: ThemeMode.light,
  ),
  AppearanceMode.dark => (
    theme: textShellTheme(TextShellPalette.dark),
    darkTheme: textShellTheme(TextShellPalette.dark),
    themeMode: ThemeMode.dark,
  ),
  AppearanceMode.paper => (
    theme: textShellTheme(TextShellPalette.paper),
    darkTheme: null,
    themeMode: ThemeMode.light,
  ),
};

ThemeData _build(TextShellPalette palette) {
  final scheme = switch (palette) {
    TextShellPalette.light => ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
    ),
    TextShellPalette.dark =>
      ColorScheme.fromSeed(
        seedColor: Colors.deepPurple,
        brightness: Brightness.dark,
      ).copyWith(
        // Dark grey, not black: bright serif text on pure black halates.
        surface: const Color(0xFF161616),
        onSurface: const Color(0xFFE3DED6),
        surfaceContainerLowest: const Color(0xFF121212),
        surfaceContainerLow: const Color(0xFF1C1C1C),
        surfaceContainer: const Color(0xFF202020),
        surfaceContainerHigh: const Color(0xFF262626),
        surfaceContainerHighest: const Color(0xFF2C2C2C),
      ),
    TextShellPalette.paper =>
      ColorScheme.fromSeed(seedColor: const Color(0xFF8D6E4C)).copyWith(
        // Warm off-white page and ink; chrome a step darker.
        surface: const Color(0xFFF6F0E3),
        onSurface: const Color(0xFF2B2620),
        surfaceContainerLowest: const Color(0xFFF9F4EA),
        surfaceContainerLow: const Color(0xFFF2EBDC),
        surfaceContainer: const Color(0xFFEDE4D1),
        surfaceContainerHigh: const Color(0xFFE7DDC8),
        surfaceContainerHighest: const Color(0xFFE1D6BF),
        outline: const Color(0xFF8E8270),
        outlineVariant: const Color(0xFFD3C7AF),
      ),
  };
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final reader = switch (palette) {
    TextShellPalette.light => ReaderColors.light(scheme),
    TextShellPalette.dark => ReaderColors.dark(scheme),
    TextShellPalette.paper => ReaderColors.paper(scheme),
  };
  return base.copyWith(
    textTheme: textShellTextTheme(base.textTheme),
    extensions: [reader],
    appBarTheme: palette == TextShellPalette.paper
        ? AppBarTheme(backgroundColor: scheme.surfaceContainer)
        : null,
    bottomSheetTheme: palette == TextShellPalette.paper
        ? BottomSheetThemeData(backgroundColor: scheme.surfaceContainer)
        : null,
  );
}
