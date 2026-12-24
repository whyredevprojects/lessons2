import 'package:app_shell/app_shell.dart' show AppearanceMode;
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart' show ReaderColors;

/// The `MaterialApp` themes for [mode], which the text reader's options set.
({ThemeData theme, ThemeData darkTheme}) emunasThemes(AppearanceMode mode) => (
  theme: mode == AppearanceMode.paper
      ? _paper(emunasTheme(Brightness.light))
      : emunasTheme(Brightness.light),
  darkTheme: emunasTheme(Brightness.dark),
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
    extensions: [ReaderColors.paper(scheme)],
  );
}

/// The app's colors: those of the Library site (library.emunas.com). The
/// page colors are repeated where the app has not drawn yet: `web/` and
/// Android's `values*/styles.xml`.
ThemeData emunasTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF7A2E1F),
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: switch (brightness) {
      Brightness.light => scheme.copyWith(
        primary: const Color(0xFF7A2E1F),
        onPrimary: const Color(0xFFFFFDF8),
        secondaryContainer: const Color(0xFFF3E6BD),
        onSecondaryContainer: const Color(0xFF1C1A17),
        surface: const Color(0xFFFBF8F1),
        surfaceContainerLowest: const Color(0xFFFFFDF8),
        surfaceContainerLow: const Color(0xFFF7F2E8),
        surfaceContainer: const Color(0xFFF2EDE2),
        surfaceContainerHigh: const Color(0xFFECE6D9),
        surfaceContainerHighest: const Color(0xFFE6DFD0),
        onSurface: const Color(0xFF1C1A17),
        onSurfaceVariant: const Color(0xFF575248),
        outline: const Color(0xFF8C8578),
        outlineVariant: const Color(0xFFDDD5C5),
      ),
      Brightness.dark => scheme.copyWith(
        primary: const Color(0xFFE4A483),
        onPrimary: const Color(0xFF16140F),
        secondaryContainer: const Color(0xFF4A3F22),
        onSecondaryContainer: const Color(0xFFEDE7DA),
        surface: const Color(0xFF16140F),
        surfaceContainerLowest: const Color(0xFF0F0D0A),
        surfaceContainerLow: const Color(0xFF1F1C16),
        surfaceContainer: const Color(0xFF24211A),
        surfaceContainerHigh: const Color(0xFF2E2A22),
        surfaceContainerHighest: const Color(0xFF38332A),
        onSurface: const Color(0xFFEDE7DA),
        onSurfaceVariant: const Color(0xFFB5AD9D),
        outline: const Color(0xFF7A7366),
        outlineVariant: const Color(0xFF38332A),
      ),
    },
  );
}
