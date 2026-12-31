import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/reader/class_sheet.dart';

ChapterAlignmentsLecture _class(String id) => ChapterAlignmentsLecture(
  id: id,
  url: 'u/$id',
  title: 'Class $id',
  seriesId: '0',
  series: 'T',
  part: '',
  durationSeconds: 600,
  alignment: '',
);

void main() {
  testWidgets('classes on the chapter beside this one come last, under a '
      'heading, and say from when they are here', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ClassSheet(
            classes: [_class('A'), _class('B')],
            parts: const {
              'A': (note: 'Introduction, then here from 20:55', beside: true),
            },
            onSelect: (_) {},
          ),
        ),
      ),
    );
    double top(Finder f) => tester.getTopLeft(f).dy;
    final heading = find.text(englishWords.classesBeside);
    expect(top(find.text('Class B')), lessThan(top(heading)));
    expect(top(heading), lessThan(top(find.text('Class A'))));
    expect(
      find.textContaining('Introduction, then here from 20:55'),
      findsOneWidget,
    );
  });

  testWidgets('a class the text cannot follow says so', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ClassSheet(
            classes: [_class('A'), _class('B')],
            unfollowed: const {'B'},
            onSelect: (_) {},
          ),
        ),
      ),
    );
    Finder says(String id) => find.descendant(
      of: find.byKey(ValueKey('reader-class-$id')),
      matching: find.textContaining(englishWords.noFollowAlong),
    );
    expect(says('A'), findsNothing);
    expect(says('B'), findsOneWidget);
  });
}
