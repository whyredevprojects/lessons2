import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('English for an English device, Hebrew for any other', () {
    InterfaceLanguage on(List<String> codes) =>
        InterfaceLanguage.forDevice([for (final c in codes) Locale(c)]);
    expect(on(['en']), InterfaceLanguage.english);
    expect(on(['he']), InterfaceLanguage.hebrew);
    // The old code, which Android still reports, becomes the new one.
    expect(on(['iw']), InterfaceLanguage.hebrew);
    expect(on(['fr', 'en']), InterfaceLanguage.hebrew);
    expect(on(['en', 'he']), InterfaceLanguage.english);
    expect(on([]), InterfaceLanguage.english);
    expect(on(['und']), InterfaceLanguage.english);
  });

  test('a saved language is one of the two, or the device\'s', () {
    expect(InterfaceLanguage.byCode('he'), InterfaceLanguage.hebrew);
    expect(InterfaceLanguage.byCode('system'), isNull);
    expect(InterfaceLanguage.byCode('fr'), isNull);
  });

  test('every word is in both languages, with the same placeholders', () {
    Map<String, dynamic> read(String code) =>
        (jsonDecode(File('arb/app_$code.arb').readAsStringSync())
              as Map<String, dynamic>)
          ..removeWhere((k, _) => k.startsWith('@'));
    final en = read('en');
    final he = read('he');
    expect(he.keys.toSet(), en.keys.toSet());
    final about = jsonDecode(File('arb/app_en.arb').readAsStringSync()) as Map;
    for (final key in en.keys) {
      expect(he[key], isNotEmpty, reason: key);
      final names = (about['@$key'] as Map?)?['placeholders'] as Map?;
      for (final name in names?.keys ?? const <Object?>[]) {
        expect(he[key], contains('{$name'), reason: key);
      }
    }
  });

  test('counts read well', () {
    final he = lookupAppLocalizations(InterfaceLanguage.hebrew.locale);
    expect(englishWords.classCount(1), '1 class');
    expect(englishWords.classCount(1234567), '1,234,567 classes');
    expect(he.classCount(1), 'שיעור אחד');
    expect(he.classCount(2), 'שני שיעורים');
    expect(he.classCount(20), '20 שיעורים');
  });

  test('a text is marked only when a screen could reorder it', () {
    expect(directed('Noach 5749'), 'Noach 5749');
    expect(directed('Noach (part 2)'), ltr('Noach (part 2)'));
    expect(directed('Chanukah חנוכה'), ltr('Chanukah חנוכה'));
    expect(directed('"חנוכה" one'), rtl('"חנוכה" one'));
  });

  testWidgets('Material has both languages, and Hebrew runs right to left', (
    tester,
  ) async {
    for (final language in InterfaceLanguage.values) {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          locale: language.locale,
          supportedLocales: [
            for (final l in InterfaceLanguage.values) l.locale,
          ],
          localizationsDelegates: interfaceDelegates,
          home: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(context.l10n.localeName, language.code);
      expect(
        Directionality.of(context),
        language == InterfaceLanguage.hebrew
            ? TextDirection.rtl
            : TextDirection.ltr,
      );
      expect(
        MaterialLocalizations.of(context).backButtonTooltip,
        language == InterfaceLanguage.hebrew ? 'הקודם' : 'Back',
      );
    }
  });
}
