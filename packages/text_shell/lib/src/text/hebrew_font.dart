import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The book's Hebrew text is set in Taamey D (Ben Denckla, from Yoram Gnat's
/// Taamey Frank CLM; GPL-2 with a font exception), bundled by this package
/// (`fonts/`, declared in its pubspec). Its Latin glyphs come from Century
/// Schoolbook, so numbers and punctuation inside a Hebrew line match it.
///
/// Apply it to the book's text only, not to the app's chrome.
TextStyle hebrewStyle(TextStyle? style) => (style ?? const TextStyle())
    .copyWith(fontFamily: _family, package: _package);

const _family = 'Taamey D';
const _package = 'text_shell';

/// Adds the font's license to the app's licenses page. Idempotent.
void registerHebrewFontLicense() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(['Taamey D (font)'], _license);
  });
}

var _registered = false;

const _license = '''
Taamey D 1.2
Copyright (c) 2021, Ben Denckla, with Reserved Font Name 'Taamey D'.

Taamey D's glyphs are derived from those of Taamey Frank CLM Medium.
Hebrew glyphs (letters, vowels, & cantillation marks) copyright (c) 2009-2010,
Yoram Gnat. Latin glyphs taken from Century Schoolbook L font, copyright (c)
1999 by (URW)++ Design & Development.

This Font Software is licensed under the GNU General Public License Version 2
(http://www.gnu.org/licenses/old-licenses/gpl-2.0.html), with this exception:
if you create a document which uses this font, and embed this font or
unaltered portions of this font into the document, this font does not by
itself cause the resulting document to be covered by the GNU General Public
License.

The font is unmodified. Its corresponding source:
https://bdenckla.github.io/MAM-basics/taamey-d/downloads/''';
