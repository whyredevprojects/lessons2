import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart';

/// The guide's own colours: the tints of its cards and the rules beside
/// its callouts, one set per shell palette (light, paper, dark). Never
/// amber, which means "now playing" (the reader's `followFill` and
/// `followBar`) and nothing else.
///
/// The shell's themes don't carry it: [of] picks the set by the palette
/// the theme's `ReaderColors` names (by brightness for a theme without
/// one), so an app registers nothing.
@immutable
class StudyColors extends ThemeExtension<StudyColors> {
  const StudyColors({
    required this.sageFill,
    required this.sageRule,
    required this.sageInk,
    required this.slateFill,
    required this.slateRule,
    required this.slateInk,
    required this.lilacRule,
    required this.lilacInk,
    required this.calloutFill,
  });

  /// On the light page.
  factory StudyColors.light() => const StudyColors(
    sageFill: Color(0xFFEEF5EC),
    sageRule: Color(0xFF6E9A6A),
    sageInk: Color(0xFF3B6537),
    slateFill: Color(0xFFEDF1F7),
    slateRule: Color(0xFF6C7FA6),
    slateInk: Color(0xFF41527A),
    lilacRule: Color(0xFF8E7BB0),
    lilacInk: Color(0xFF5B4880),
    calloutFill: Color(0xFFF2F0F4),
  );

  /// On warm paper: the light set's hues blended 10% toward the page.
  factory StudyColors.paper(ColorScheme scheme) {
    final light = StudyColors.light();
    Color toPage(Color c) => Color.lerp(c, scheme.surface, 0.1)!;
    return StudyColors(
      sageFill: toPage(light.sageFill),
      sageRule: light.sageRule,
      sageInk: light.sageInk,
      slateFill: toPage(light.slateFill),
      slateRule: light.slateRule,
      slateInk: light.slateInk,
      lilacRule: light.lilacRule,
      lilacInk: light.lilacInk,
      calloutFill: scheme.surfaceContainerLow,
    );
  }

  /// On the dark grey page: each hue at 14% over the page, rules and inks
  /// lighter.
  factory StudyColors.dark(ColorScheme scheme) {
    Color over(Color c) =>
        Color.alphaBlend(c.withValues(alpha: 0.14), scheme.surface);
    const sage = Color(0xFF8FBF8A);
    const slate = Color(0xFF93A6CC);
    const lilac = Color(0xFFB3A1D4);
    return StudyColors(
      sageFill: over(sage),
      sageRule: sage,
      sageInk: const Color(0xFFAED6A9),
      slateFill: over(slate),
      slateRule: slate,
      slateInk: const Color(0xFFB4C4E4),
      lilacRule: lilac,
      lilacInk: const Color(0xFFCBBDE6),
      calloutFill: scheme.surfaceContainerLow,
    );
  }

  /// The set for [palette] over [scheme].
  factory StudyColors.forPalette(
    TextShellPalette palette,
    ColorScheme scheme,
  ) => switch (palette) {
    TextShellPalette.light => StudyColors.light(),
    TextShellPalette.paper => StudyColors.paper(scheme),
    TextShellPalette.dark => StudyColors.dark(scheme),
  };

  /// A mashal's card, its rule and its lead's ink.
  final Color sageFill;
  final Color sageRule;
  final Color sageInk;

  /// A story's card, its rule and its lead's ink.
  final Color slateFill;
  final Color slateRule;
  final Color slateInk;

  /// "In practice" (avodah): its start rule and its lead's ink.
  final Color lilacRule;
  final Color lilacInk;

  /// The quiet callout behind a section's "In short".
  final Color calloutFill;

  /// The theme's own [StudyColors] if it has them, else the set for the
  /// palette its reader colours name, else for its brightness.
  static StudyColors of(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.extension<StudyColors>() case final own?) return own;
    final palette =
        ReaderColors.of(context).palette ??
        (theme.brightness == Brightness.dark
            ? TextShellPalette.dark
            : TextShellPalette.light);
    return StudyColors.forPalette(palette, theme.colorScheme);
  }

  @override
  StudyColors copyWith({
    Color? sageFill,
    Color? sageRule,
    Color? sageInk,
    Color? slateFill,
    Color? slateRule,
    Color? slateInk,
    Color? lilacRule,
    Color? lilacInk,
    Color? calloutFill,
  }) => StudyColors(
    sageFill: sageFill ?? this.sageFill,
    sageRule: sageRule ?? this.sageRule,
    sageInk: sageInk ?? this.sageInk,
    slateFill: slateFill ?? this.slateFill,
    slateRule: slateRule ?? this.slateRule,
    slateInk: slateInk ?? this.slateInk,
    lilacRule: lilacRule ?? this.lilacRule,
    lilacInk: lilacInk ?? this.lilacInk,
    calloutFill: calloutFill ?? this.calloutFill,
  );

  @override
  StudyColors lerp(StudyColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return StudyColors(
      sageFill: c(sageFill, other.sageFill),
      sageRule: c(sageRule, other.sageRule),
      sageInk: c(sageInk, other.sageInk),
      slateFill: c(slateFill, other.slateFill),
      slateRule: c(slateRule, other.slateRule),
      slateInk: c(slateInk, other.slateInk),
      lilacRule: c(lilacRule, other.lilacRule),
      lilacInk: c(lilacInk, other.lilacInk),
      calloutFill: c(calloutFill, other.calloutFill),
    );
  }
}
