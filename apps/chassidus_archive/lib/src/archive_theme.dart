import 'package:app_shell/app_shell.dart' show AppearanceMode;
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart' show ReaderColors;
import 'package:ui/ui.dart' show ListRowTheme;

/// The `MaterialApp` themes for [mode], which the text reader's options set.
({ThemeData theme, ThemeData darkTheme}) archiveThemes(AppearanceMode mode) => (
  theme: mode == AppearanceMode.paper
      ? _paper(archiveTheme(Brightness.light))
      : archiveTheme(Brightness.light),
  darkTheme: archiveTheme(Brightness.dark),
);

/// [light] on a warmer, darker page, as a printed sefer.
ThemeData _paper(ThemeData light) {
  final scheme = light.colorScheme.copyWith(
    surface: const Color(0xFFF1E6CF),
    surfaceContainerLowest: const Color(0xFFF7EEDC),
    surfaceContainerLow: const Color(0xFFEDE1C8),
    surfaceContainer: const Color(0xFFE8DBC0),
    surfaceContainerHigh: const Color(0xFFE2D4B7),
    surfaceContainerHighest: const Color(0xFFDCCDAE),
    outlineVariant: const Color(0xFFCFBF9F),
  );
  return ThemeData(
    colorScheme: scheme,
    extensions: [ReaderColors.paper(scheme), ListRowTheme.of(scheme)],
  );
}

/// The app's colors: navy and gold. The page
/// colors are repeated where the app has not drawn yet: `web/` and
/// Android's `values*/styles.xml`.
ThemeData archiveTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF1F3A5F),
    brightness: brightness,
  );
  final colors = switch (brightness) {
    Brightness.light => scheme.copyWith(
      primary: const Color(0xFF1F3A5F),
      onPrimary: const Color(0xFFFFFFFF),
      secondaryContainer: const Color(0xFFF3E3BC),
      onSecondaryContainer: const Color(0xFF1A1C20),
      surface: const Color(0xFFFAF9F6),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFF4F3EF),
      surfaceContainer: const Color(0xFFEEEDE9),
      surfaceContainerHigh: const Color(0xFFE8E7E3),
      surfaceContainerHighest: const Color(0xFFE2E1DC),
      onSurface: const Color(0xFF1A1C20),
      onSurfaceVariant: const Color(0xFF4D525B),
      outline: const Color(0xFF7E838C),
      outlineVariant: const Color(0xFFD6D6D1),
    ),
    Brightness.dark => scheme.copyWith(
      primary: const Color(0xFFA9C3EA),
      onPrimary: const Color(0xFF11151B),
      secondaryContainer: const Color(0xFF4A3F22),
      onSecondaryContainer: const Color(0xFFE4E6EA),
      surface: const Color(0xFF11151B),
      surfaceContainerLowest: const Color(0xFF0B0E13),
      surfaceContainerLow: const Color(0xFF181D25),
      surfaceContainer: const Color(0xFF1D232C),
      surfaceContainerHigh: const Color(0xFF272E38),
      surfaceContainerHighest: const Color(0xFF323A45),
      onSurface: const Color(0xFFE4E6EA),
      onSurfaceVariant: const Color(0xFFAAB0BA),
      outline: const Color(0xFF747B86),
      outlineVariant: const Color(0xFF323A45),
    ),
  };
  return ThemeData(colorScheme: colors, extensions: [ListRowTheme.of(colors)]);
}
