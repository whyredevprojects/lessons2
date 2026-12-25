import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts_lite.dart';

/// The shell's two typefaces, split by what the words are rather than where
/// they sit:
///
/// - The book's own words (the reader, the outline's headings, quoted
///   snippets) are set in Frank Ruhl Libre, the open Frank Ruehl that most
///   printed seforim use. It has real weights, so bold headings are drawn
///   bold instead of smeared. It has nikkud but no cantillation marks, which
///   the book doesn't use.
/// - Everything the app says (tabs, buttons, times, English) is set in Noto
///   Sans Hebrew, which has Latin drawn to match, so the chrome looks the
///   same on every platform instead of falling back to whatever Hebrew the
///   OS has.
///
/// Both come from Google Fonts at runtime and are cached on the device
/// (`google_fonts`); until they arrive, text renders in the platform font. An
/// app that has the files among its assets, by Google's names for them, uses
/// those ([useBundledFontsOnly]).
const _textFamily = 'Frank Ruhl Libre';
const _interfaceFamily = 'Noto Sans Hebrew';

/// [style] in the book's typeface. Apply it to the book's text only, not to
/// the app's chrome.
///
/// Set the weight before calling this, not after: the font file is chosen
/// from [style]'s weight, so a later `copyWith(fontWeight: …)` keeps the
/// regular file and Flutter fakes the bold.
TextStyle hebrewStyle(TextStyle? style) =>
    GoogleFontsLite.getFont(_textFamily, textStyle: style);

/// [base] in the interface typeface, for an app on this shell to put in its
/// `ThemeData`.
TextTheme textShellTextTheme(TextTheme base) =>
    GoogleFontsLite.getTextTheme(_interfaceFamily, base);

/// For an app that has its fonts among its assets: none is ever fetched, and
/// one that is missing renders in the platform font.
void useBundledFontsOnly() =>
    GoogleFontsLite.config.allowRuntimeFetching = false;

/// Adds both fonts' licenses to the app's licenses page. Idempotent.
void registerFontLicenses() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in const [
      (_textFamily, 'FrankRuhlLibre-OFL.txt'),
      (_interfaceFamily, 'NotoSansHebrew-OFL.txt'),
    ]) {
      final text = await rootBundle.loadString(
        'packages/text_shell/licenses/$file',
      );
      yield LicenseEntryWithLineBreaks([family], text);
    }
  });
}

var _registered = false;
