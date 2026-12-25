import 'package:chassidus_archive/src/language_filter.dart';
import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/sample_archive.dart';

void main() {
  ProviderContainer container(LanguageFilterStore store) {
    final c = ProviderContainer(
      overrides: [languageFilterStoreProvider.overrideWithValue(store)],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('all three until a choice, which is kept', () {
    final store = MemoryLanguageFilterStore();
    final first = container(store);
    expect(first.read(languageFilterProvider).isAll, isTrue);
    first.read(languageFilterProvider.notifier).toggle(SpokenLanguage.english);
    expect(container(store).read(languageFilterProvider), {
      SpokenLanguage.hebrew,
      SpokenLanguage.yiddish,
    });
  });

  test('the last language stays on', () {
    final c = container(MemoryLanguageFilterStore(['yi']));
    c.read(languageFilterProvider.notifier).toggle(SpokenLanguage.yiddish);
    expect(c.read(languageFilterProvider), {SpokenLanguage.yiddish});
  });

  test('a saved choice with no language known is no choice', () {
    final c = container(MemoryLanguageFilterStore(['xx']));
    expect(c.read(languageFilterProvider).isAll, isTrue);
  });

  test('counts read well', () {
    expect(classCount(1), '1 class');
    expect(classCount(999), '999 classes');
    expect(classCount(1234567), '1,234,567 classes');
  });

  testWidgets('chosen from the app bar, which then names them', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              actions: [LanguageFilterButton(catalog: sampleCatalog())],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    expect(find.text('3 classes'), findsOneWidget, reason: 'Yiddish');
    await tester.tap(find.text('Hebrew'));
    await tester.pumpAndSettle();
    expect(find.text('EN + YI'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('YI'), findsOneWidget);
    expect(find.textContaining('At least one stays on'), findsOneWidget);
  });
}
