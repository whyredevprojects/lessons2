/// The words of the interface, in English and Hebrew.
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import 'src/bidi.dart';
import 'src/generated/app_localizations.dart';
import 'src/generated/app_localizations_en.dart';

export 'src/bidi.dart';
export 'src/generated/app_localizations.dart'
    show AppLocalizations, lookupAppLocalizations;

/// The interface's languages, each named in itself.
enum InterfaceLanguage {
  english(Locale('en'), 'English'),
  hebrew(Locale('he'), 'עברית');

  const InterfaceLanguage(this.locale, this.nativeName);

  final Locale locale;
  final String nativeName;

  String get code => locale.languageCode;

  /// The language saved as [code], or null (follow the device).
  static InterfaceLanguage? byCode(String code) {
    for (final l in values) {
      if (l.code == code) return l;
    }
    return null;
  }

  /// The language for a device that prefers [deviceLocales], in order.
  ///
  /// English for an English device and Hebrew for any other: whoever reads
  /// the device in French or Yiddish is likelier to read Hebrew than
  /// English. Only the first counts, since most devices list English
  /// somewhere. A device that reports none gets English.
  static InterfaceLanguage forDevice(List<Locale> deviceLocales) {
    final first = deviceLocales.firstOrNull?.languageCode;
    return first == null || first == 'und' || first == 'en' ? english : hebrew;
  }
}

/// What every app's `MaterialApp.localizationsDelegates` holds.
const interfaceDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension InterfaceWords on BuildContext {
  /// The interface's words here. English where no app set a language (a
  /// widget shown by itself, in a test or a preview).
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      englishWords;
}

/// The English words, for code with no context and no language of its own.
final AppLocalizations englishWords = AppLocalizationsEn();

extension AppWords on AppLocalizations {
  bool get isHebrew => localeName == InterfaceLanguage.hebrew.code;

  /// [text], in the interface's language, among text of another direction.
  String among(String text) => isHebrew ? rtl(text) : text;

  /// Words of an app's own, which stay in the app rather than in this
  /// package.
  T pick<T>({required T en, required T he}) => isHebrew ? he : en;
}

/// [child] in the interface's direction, inside something laid out in its
/// own (a book's text, a study guide).
class InterfaceDirection extends StatelessWidget {
  const InterfaceDirection({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: context.l10n.isHebrew
        ? TextDirection.rtl
        : TextDirection.ltr,
    child: child,
  );
}

/// The languages classes are given in, by their codes.
extension LanguageNames on AppLocalizations {
  String languageName(String code) => switch (code) {
    'en' => languageEnglish,
    'he' => languageHebrew,
    'yi' => languageYiddish,
    _ => code,
  };
}
