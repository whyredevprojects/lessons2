import 'package:material_ui/material_ui.dart';

import '../text/text_shell_theme.dart';

/// The site's discussion accent (side border of the line under discussion,
/// play buttons).
const readerAccent = Color(0xFFC08A2E);

/// The reader's own colours, per theme: the follow-along highlight, the
/// marked-line tint and the line play buttons. The shell's themes carry one
/// each (`textShellTheme`); [of] falls back by brightness for a theme that
/// doesn't.
@immutable
class ReaderColors extends ThemeExtension<ReaderColors> {
  const ReaderColors({
    required this.followFill,
    required this.followBar,
    required this.markedFill,
    required this.playFill,
    required this.playBorder,
    required this.playIcon,
    required this.otherBorder,
    required this.otherIcon,
    this.toolbar,
    this.palette,
  });

  /// Today's light look (the site's colours).
  factory ReaderColors.light(ColorScheme scheme) => ReaderColors(
    followFill: readerAccent.withValues(alpha: 0.09),
    followBar: readerAccent,
    markedFill: scheme.tertiaryContainer.withValues(alpha: 0.7),
    playFill: const Color(0xFFFFFAF0),
    playBorder: const Color(0xFFD9C49C),
    playIcon: const Color(0xFFA06F1C),
    otherBorder: const Color(0xFFCDBB98),
    otherIcon: const Color(0xFFB9A47E),
    palette: TextShellPalette.light,
  );

  /// Dark grey page: a stronger, lighter amber so the highlight still shows,
  /// a subdued marked tint, and dark play buttons (no cream discs).
  factory ReaderColors.dark(ColorScheme scheme) => ReaderColors(
    followFill: _darkAccent.withValues(alpha: 0.17),
    followBar: _darkAccent,
    // Cool and a step lighter, so it never reads as the warm followed line.
    markedFill: const Color(0xFF5A7FA8).withValues(alpha: 0.38),
    playFill: const Color(0xFF2A2520),
    playBorder: const Color(0xFF6B5A3E),
    playIcon: _darkAccent,
    otherBorder: const Color(0xFF5A5040),
    otherIcon: const Color(0xFF8C7D63),
    palette: TextShellPalette.dark,
  );

  /// Warm paper: a stronger amber wash than light so it reads on the sepia
  /// page, a sage marked tint that stays apart from it, and the toolbar one
  /// step darker than the page.
  factory ReaderColors.paper(ColorScheme scheme) => ReaderColors(
    followFill: readerAccent.withValues(alpha: 0.14),
    followBar: readerAccent,
    markedFill: const Color(0xFFD5DEC9),
    playFill: const Color(0xFFFBF6EA),
    playBorder: const Color(0xFFD9C49C),
    playIcon: const Color(0xFFA06F1C),
    otherBorder: const Color(0xFFCDBB98),
    otherIcon: const Color(0xFFB9A47E),
    toolbar: scheme.surfaceContainer,
    palette: TextShellPalette.paper,
  );

  static const _darkAccent = Color(0xFFD9A85A);

  /// The fill behind the line being followed.
  final Color followFill;

  /// The fill behind the words being read, over [followFill].
  Color get wordsFill => followBar.withValues(alpha: 0.28);

  /// The start-side bar beside the line being followed.
  final Color followBar;

  /// The tint of a marked line (one that plays another teacher).
  final Color markedFill;

  /// A line play button that plays the reader's teacher.
  final Color playFill;
  final Color playBorder;
  final Color playIcon;

  /// A line play button that plays another teacher (hollow, muted).
  final Color otherBorder;
  final Color otherIcon;

  /// The reader toolbar's background; null leaves it on the page.
  final Color? toolbar;

  /// Which of the shell's palettes these are, so an extension can pick its
  /// own colours to match (null for colours made otherwise).
  final TextShellPalette? palette;

  /// The theme's reader colours, or the light / dark defaults for its
  /// brightness when the theme has none.
  static ReaderColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<ReaderColors>() ??
        (theme.brightness == Brightness.dark
            ? ReaderColors.dark(theme.colorScheme)
            : ReaderColors.light(theme.colorScheme));
  }

  @override
  ReaderColors copyWith({
    Color? followFill,
    Color? followBar,
    Color? markedFill,
    Color? playFill,
    Color? playBorder,
    Color? playIcon,
    Color? otherBorder,
    Color? otherIcon,
    Color? toolbar,
    TextShellPalette? palette,
  }) => ReaderColors(
    followFill: followFill ?? this.followFill,
    followBar: followBar ?? this.followBar,
    markedFill: markedFill ?? this.markedFill,
    playFill: playFill ?? this.playFill,
    playBorder: playBorder ?? this.playBorder,
    playIcon: playIcon ?? this.playIcon,
    otherBorder: otherBorder ?? this.otherBorder,
    otherIcon: otherIcon ?? this.otherIcon,
    toolbar: toolbar ?? this.toolbar,
    palette: palette ?? this.palette,
  );

  @override
  ReaderColors lerp(ReaderColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return ReaderColors(
      followFill: c(followFill, other.followFill),
      followBar: c(followBar, other.followBar),
      markedFill: c(markedFill, other.markedFill),
      playFill: c(playFill, other.playFill),
      playBorder: c(playBorder, other.playBorder),
      playIcon: c(playIcon, other.playIcon),
      otherBorder: c(otherBorder, other.otherBorder),
      otherIcon: c(otherIcon, other.otherIcon),
      // A missing toolbar colour fades to and from transparent.
      toolbar: toolbar == null && other.toolbar == null
          ? null
          : Color.lerp(toolbar, other.toolbar, t),
      palette: t < 0.5 ? palette : other.palette,
    );
  }
}
