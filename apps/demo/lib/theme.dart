import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// CODEX — an editorial, electric brand identity.
///
/// Deep ink violet primary, electric coral accent, parchment cream surface,
/// sun-yellow tertiary. Sharp corners, bordered cards, heavy weight contrast
/// in type. The vibe is somewhere between a hand-bound manuscript and a
/// risograph zine.
class CodexPalette {
  const CodexPalette._();

  // Primary — deep ink violet. The voice of the brand.
  static const ink = Color(0xFF2D1B4E);
  static const inkBright = Color(0xFF5D3A8E);

  // Secondary — electric coral. Highlights, calls-to-action, the live wire.
  static const coral = Color(0xFFFF5B3F);
  static const coralSoft = Color(0xFFFFE0D6);
  static const coralDeep = Color(0xFF7A1F0F);

  // Tertiary — sun yellow. Highlighter, marginalia, the underline.
  static const sun = Color(0xFFF5C518);
  static const sunSoft = Color(0xFFFFF0B8);
  static const sunDeep = Color(0xFF4A3A0A);

  // Surface — warm parchment. Paper, not screen.
  static const parchment = Color(0xFFF7F0E0);
  static const parchmentDeep = Color(0xFFE8DDC7);
  static const parchmentBright = Color(0xFFFCFAF2);
  static const cream = Color(0xFFF5EBD8);

  // Ink for text & outlines on light surfaces.
  static const charcoal = Color(0xFF1A1416);
  static const taupe = Color(0xFF6B5849);
  static const mist = Color(0xFFA89888);

  // Errors — a confident editorial red, not a fire alarm.
  static const ruby = Color(0xFFC8102E);

  // Dark-mode surfaces — reading by candlelight.
  static const midnight = Color(0xFF1A0F2E);
  static const midnightDeep = Color(0xFF0E0820);
  static const midnightContainer = Color(0xFF2A1A45);
}

/// Build the CODEX light theme.
ThemeData buildCodexLightTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: CodexPalette.ink,
    onPrimary: CodexPalette.cream,
    primaryContainer: CodexPalette.inkBright,
    onPrimaryContainer: CodexPalette.cream,
    secondary: CodexPalette.coral,
    onSecondary: CodexPalette.charcoal,
    secondaryContainer: CodexPalette.coralSoft,
    onSecondaryContainer: CodexPalette.coralDeep,
    tertiary: CodexPalette.sun,
    onTertiary: CodexPalette.charcoal,
    tertiaryContainer: CodexPalette.sunSoft,
    onTertiaryContainer: CodexPalette.sunDeep,
    error: CodexPalette.ruby,
    onError: CodexPalette.cream,
    errorContainer: Color(0xFFFFD6D6),
    onErrorContainer: Color(0xFF5C0612),
    surface: CodexPalette.parchment,
    onSurface: CodexPalette.charcoal,
    onSurfaceVariant: CodexPalette.taupe,
    surfaceContainerLowest: CodexPalette.parchmentBright,
    surfaceContainerLow: Color(0xFFF5EDDB),
    surfaceContainer: Color(0xFFF2E9D6),
    surfaceContainerHigh: Color(0xFFEDE3D0),
    surfaceContainerHighest: CodexPalette.parchmentDeep,
    outline: CodexPalette.taupe,
    outlineVariant: CodexPalette.mist,
    inverseSurface: CodexPalette.ink,
    onInverseSurface: CodexPalette.cream,
    inversePrimary: CodexPalette.coral,
    surfaceTint: CodexPalette.ink,
    shadow: CodexPalette.charcoal,
    scrim: CodexPalette.charcoal,
  );
  return _build(scheme);
}

/// Build the CODEX dark theme — the candlelit edition.
ThemeData buildCodexDarkTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: CodexPalette.coral,
    onPrimary: CodexPalette.midnightDeep,
    primaryContainer: CodexPalette.coralDeep,
    onPrimaryContainer: CodexPalette.coralSoft,
    secondary: CodexPalette.sun,
    onSecondary: CodexPalette.midnightDeep,
    secondaryContainer: CodexPalette.sunDeep,
    onSecondaryContainer: CodexPalette.sunSoft,
    tertiary: Color(0xFFD9B8FF),
    onTertiary: CodexPalette.midnightDeep,
    tertiaryContainer: CodexPalette.inkBright,
    onTertiaryContainer: CodexPalette.cream,
    error: Color(0xFFFF8A8A),
    onError: CodexPalette.midnightDeep,
    errorContainer: Color(0xFF7A0F1F),
    onErrorContainer: Color(0xFFFFD6D6),
    surface: CodexPalette.midnight,
    onSurface: CodexPalette.cream,
    onSurfaceVariant: Color(0xFFC7B8A8),
    surfaceContainerLowest: CodexPalette.midnightDeep,
    surfaceContainerLow: Color(0xFF1F1438),
    surfaceContainer: Color(0xFF241640),
    surfaceContainerHigh: CodexPalette.midnightContainer,
    surfaceContainerHighest: Color(0xFF35225A),
    outline: Color(0xFF9B8AB8),
    outlineVariant: Color(0xFF5D4A80),
    inverseSurface: CodexPalette.cream,
    onInverseSurface: CodexPalette.midnight,
    inversePrimary: CodexPalette.ink,
    surfaceTint: CodexPalette.coral,
    shadow: Colors.black,
    scrim: Colors.black,
  );
  return _build(scheme);
}

ThemeData _build(ColorScheme scheme) {
  final textTheme = _buildTextTheme(scheme.onSurface);

  // Sharp, almost-rectangular shape — no soft Material pills.
  const buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(6)),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    canvasColor: scheme.surface,
    splashFactory: InkRipple.splashFactory,
    textTheme: textTheme,
    primaryTextTheme: _buildTextTheme(scheme.onPrimary),

    appBarTheme: AppBarTheme(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.headlineSmall?.copyWith(
        color: scheme.onPrimary,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.5,
        fontStyle: FontStyle.italic,
      ),
      toolbarTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onPrimary),
      iconTheme: IconThemeData(color: scheme.onPrimary),
      actionsIconTheme: IconThemeData(color: scheme.onPrimary),
      shape: Border(
        bottom: BorderSide(color: scheme.secondary, width: 3),
      ),
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),

    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        side: BorderSide(color: scheme.onSurface, width: 2),
      ),
    ),

    listTileTheme: ListTileThemeData(
      iconColor: scheme.primary,
      textColor: scheme.onSurface,
      titleTextStyle: textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      subtitleTextStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      selectedTileColor: scheme.tertiaryContainer,
      selectedColor: scheme.onTertiaryContainer,
    ),

    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
      thickness: 1,
      space: 1,
    ),

    iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
    primaryIconTheme: IconThemeData(color: scheme.onPrimary),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.secondary,
        foregroundColor: scheme.onSecondary,
        shape: buttonShape,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w900,
          letterSpacing: 1.6,
        ),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        shape: buttonShape,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.primary,
        side: BorderSide(color: scheme.primary, width: 2),
        shape: buttonShape,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        ),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.secondary,
        shape: buttonShape,
        textStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
          decoration: TextDecoration.underline,
          decorationThickness: 2,
        ),
      ),
    ),

    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: scheme.primary,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.secondary,
      foregroundColor: scheme.onSecondary,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        side: BorderSide(color: CodexPalette.charcoal, width: 2),
      ),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: scheme.surfaceContainerHighest,
      selectedColor: scheme.tertiary,
      disabledColor: scheme.surfaceContainerHigh,
      labelStyle: textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: scheme.onSurface,
      ),
      secondaryLabelStyle: textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w800,
        color: scheme.onTertiary,
      ),
      side: BorderSide(color: scheme.onSurface, width: 1.5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),

    sliderTheme: SliderThemeData(
      trackHeight: 6,
      activeTrackColor: scheme.secondary,
      inactiveTrackColor: scheme.outlineVariant,
      thumbColor: scheme.primary,
      overlayColor: scheme.secondary.withValues(alpha: 0.16),
      valueIndicatorColor: scheme.primary,
      valueIndicatorTextStyle: textTheme.labelSmall?.copyWith(
        color: scheme.onPrimary,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.0,
      ),
      trackShape: const RectangularSliderTrackShape(),
      thumbShape: const RoundSliderThumbShape(
        enabledThumbRadius: 9,
        disabledThumbRadius: 7,
      ),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
    ),

    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.secondary,
      linearTrackColor: scheme.outlineVariant,
      circularTrackColor: scheme.outlineVariant,
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.primary,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.secondary,
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final base = textTheme.labelMedium?.copyWith(
          letterSpacing: 1.6,
          fontWeight: FontWeight.w800,
        );
        if (states.contains(WidgetState.selected)) {
          return base?.copyWith(color: scheme.onPrimary);
        }
        return base?.copyWith(color: scheme.onPrimary.withValues(alpha: 0.7));
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: scheme.onSecondary, size: 26);
        }
        return IconThemeData(
          color: scheme.onPrimary.withValues(alpha: 0.7),
          size: 24,
        );
      }),
      height: 72,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),

    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: scheme.primary,
      selectedIconTheme: IconThemeData(color: scheme.onSecondary, size: 28),
      unselectedIconTheme: IconThemeData(
        color: scheme.onPrimary.withValues(alpha: 0.7),
        size: 24,
      ),
      selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
        color: scheme.onPrimary,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.6,
      ),
      unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
        color: scheme.onPrimary.withValues(alpha: 0.7),
        fontWeight: FontWeight.w600,
        letterSpacing: 1.6,
      ),
      indicatorColor: scheme.secondary,
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
      ),
      useIndicator: true,
      labelType: NavigationRailLabelType.all,
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        side: BorderSide(color: scheme.onSurface, width: 2),
      ),
      titleTextStyle: textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w900,
        fontStyle: FontStyle.italic,
      ),
      contentTextStyle: textTheme.bodyMedium,
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onInverseSurface,
        fontWeight: FontWeight.w600,
      ),
      actionTextColor: scheme.inversePrimary,
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      elevation: 0,
    ),

    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: scheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
        side: BorderSide(color: scheme.onSurface, width: 2),
      ),
    ),

    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: const BorderRadius.all(Radius.circular(4)),
      ),
      textStyle: textTheme.labelSmall?.copyWith(
        color: scheme.onInverseSurface,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        borderSide: BorderSide(color: scheme.onSurface, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        borderSide: BorderSide(color: scheme.onSurface, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        borderSide: BorderSide(color: scheme.secondary, width: 3),
      ),
      labelStyle: textTheme.labelMedium?.copyWith(
        color: scheme.onSurfaceVariant,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w700,
      ),
    ),

    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: ZoomPageTransitionsBuilder(),
        TargetPlatform.windows: ZoomPageTransitionsBuilder(),
      },
    ),
  );
}

TextTheme _buildTextTheme(Color onSurface) {
  return TextTheme(
    displayLarge: TextStyle(
      fontSize: 64,
      fontWeight: FontWeight.w900,
      fontStyle: FontStyle.italic,
      letterSpacing: -2.0,
      height: 0.95,
      color: onSurface,
    ),
    displayMedium: TextStyle(
      fontSize: 52,
      fontWeight: FontWeight.w900,
      fontStyle: FontStyle.italic,
      letterSpacing: -1.5,
      height: 0.98,
      color: onSurface,
    ),
    displaySmall: TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w900,
      fontStyle: FontStyle.italic,
      letterSpacing: -1.0,
      height: 1.02,
      color: onSurface,
    ),
    headlineLarge: TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w900,
      letterSpacing: -0.8,
      height: 1.05,
      color: onSurface,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w900,
      letterSpacing: -0.5,
      height: 1.1,
      color: onSurface,
    ),
    headlineSmall: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
      height: 1.15,
      color: onSurface,
    ),
    titleLarge: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
      color: onSurface,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.0,
      color: onSurface,
    ),
    titleSmall: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w900,
      letterSpacing: 2.4,
      color: onSurface,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.15,
      height: 1.5,
      color: onSurface,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.15,
      height: 1.5,
      color: onSurface,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
      height: 1.45,
      color: onSurface,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.4,
      color: onSurface,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.6,
      color: onSurface,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.8,
      color: onSurface,
    ),
  );
}
