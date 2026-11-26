import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

/// Extra items sit behind a "More" group at the end of each list: closed by
/// default, opened by a tap or by the page (the playing class is in it),
/// absent with no extras, and skipped (items shown) when a list has only
/// extras.

final _toggle = find.byKey(TestKeys.moreGroupToggle);

void _view(WidgetTester tester, {double width = 390, double height = 844}) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _pump(WidgetTester tester, Widget body) =>
    tester.pumpWidget(MaterialApp(home: Scaffold(body: body)));

Widget _group({
  int count = 2,
  bool initiallyExpanded = false,
  bool collapsible = true,
  ValueChanged<bool>? onExpandedChanged,
  int mainCount = 3,
}) => CustomScrollView(
  slivers: [
    SliverList.builder(
      itemCount: mainCount,
      itemBuilder: (_, i) =>
          SizedBox(height: 56, child: Text('main $i', key: Key('main_$i'))),
    ),
    SliverMoreGroup(
      itemCount: count,
      initiallyExpanded: initiallyExpanded,
      collapsible: collapsible,
      onExpandedChanged: onExpandedChanged,
      itemBuilder: (_, i) =>
          SizedBox(height: 56, child: Text('extra $i', key: Key('extra_$i'))),
    ),
  ],
);

const _topLevel = [
  TopLevelItem(
    id: 'a',
    title: 'Series A',
    target: TopLevelTarget.navigationTag('a'),
  ),
  TopLevelItem(
    id: 'b',
    title: 'Series B',
    target: TopLevelTarget.navigationTag('b'),
  ),
  TopLevelItem(
    id: 'old_a',
    title: 'Old A',
    target: TopLevelTarget.navigationTag('old_a'),
    extra: true,
  ),
];

Widget _home(List<TopLevelItem> items, {bool moreInitiallyExpanded = false}) =>
    HomeScreen(
      homeData: HomeData(topLevelItems: items),
      moreInitiallyExpanded: moreInitiallyExpanded,
      onTopLevelItemTapped: (_) {},
      onRecentItemTapped: (_) {},
    );

const _children = [
  NavigationChild.lecture(
    Lecture(id: 'l1', title: 'Class 1', durationSeconds: 60),
  ),
  NavigationChild.series(Series(id: 's1', title: 'Series X')),
  NavigationChild.series(
    Series(id: 's1_old', title: 'Series X (unedited)', extra: true),
  ),
];

Widget _tag(
  List<NavigationChild> children, {
  bool Function(NavigationChild)? isExtra,
}) => NavigationTagScreen(
  children: children,
  isExtra: isExtra,
  onChildTapped: (_) {},
);

Finder _child(UserTarget t) => find.byKey(TestKeys.navigationChildTile(t.key));

const _series = Series(id: 's', title: 'New Class');
const _lectures = [
  Lecture(id: 'p1', title: 'Part one', durationSeconds: 60),
  Lecture(id: 'p2', title: 'Part two', durationSeconds: 60),
  Lecture(
    id: 'p1_old',
    title: 'Part one (unedited)',
    durationSeconds: 60,
    extra: true,
  ),
];

Widget _seriesScreen(List<Lecture> lectures, {Widget? notice}) => SeriesScreen(
  series: _series,
  lectures: lectures,
  notice: notice,
  onLectureTapped: (_) {},
  onToggleFavorite: () {},
);

void main() {
  group('SliverMoreGroup', () {
    testWidgets('is collapsed by default, labelled with the count', (
      tester,
    ) async {
      await _pump(tester, _group());
      expect(find.text('More (2)'), findsOneWidget);
      expect(find.byKey(const Key('extra_0')), findsNothing);
      expect(find.byKey(const Key('main_0')), findsOneWidget);
    });

    testWidgets('expands on tap and collapses on another', (tester) async {
      final changes = <bool>[];
      await _pump(tester, _group(onExpandedChanged: changes.add));
      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('extra_0')), findsOneWidget);
      expect(find.byKey(const Key('extra_1')), findsOneWidget);
      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('extra_0')), findsNothing);
      expect(changes, [true, false]);
    });

    testWidgets('collapsible: false shows the items with no toggle', (
      tester,
    ) async {
      await _pump(tester, _group(collapsible: false, mainCount: 0));
      expect(_toggle, findsNothing);
      expect(find.byKey(const Key('extra_0')), findsOneWidget);
      expect(find.byKey(const Key('extra_1')), findsOneWidget);
    });

    testWidgets('stays expanded when scrolled off screen and back', (
      tester,
    ) async {
      _view(tester, height: 400);
      await _pump(
        tester,
        CustomScrollView(
          slivers: [
            SliverMoreGroup(
              itemCount: 1,
              itemBuilder: (_, _) =>
                  const SizedBox(height: 56, child: Text('extra')),
            ),
            SliverList.builder(
              itemCount: 40,
              itemBuilder: (_, i) => SizedBox(height: 56, child: Text('r$i')),
            ),
          ],
        ),
      );
      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      expect(find.text('extra'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(_toggle, findsNothing);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 4000));
      await tester.pumpAndSettle();
      expect(find.text('extra'), findsOneWidget);
    });

    testWidgets('initiallyExpanded opens it', (tester) async {
      await _pump(tester, _group(initiallyExpanded: true));
      expect(find.byKey(const Key('extra_0')), findsOneWidget);
    });

    testWidgets('initiallyExpanded turning true later opens it while the '
        'toggle is untouched, and never closes it', (tester) async {
      await _pump(tester, _group());
      expect(find.byKey(const Key('extra_0')), findsNothing);
      await _pump(tester, _group(initiallyExpanded: true));
      expect(find.byKey(const Key('extra_0')), findsOneWidget);
      await _pump(tester, _group());
      expect(find.byKey(const Key('extra_0')), findsOneWidget);
    });

    testWidgets('initiallyExpanded turning true after the reader used the '
        'toggle changes nothing', (tester) async {
      await _pump(tester, _group());
      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      await _pump(tester, _group(initiallyExpanded: true));
      expect(find.byKey(const Key('extra_0')), findsNothing);
    });

    testWidgets('the toggle is one button with its expanded state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _group());
      expect(
        tester.getSemantics(_toggle),
        matchesSemantics(
          label: 'More, 2 items',
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
          hasTapAction: true,
        ),
      );
      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(_toggle),
        matchesSemantics(
          label: 'More, 2 items',
          isButton: true,
          hasExpandedState: true,
          isExpanded: true,
          hasTapAction: true,
        ),
      );
      expect(tester.getSize(_toggle).height, greaterThanOrEqualTo(48));
      handle.dispose();
    });

    testWidgets('one item reads "1 item"', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _group(count: 1));
      expect(find.text('More (1)'), findsOneWidget);
      expect(
        tester.getSemantics(_toggle),
        matchesSemantics(
          label: 'More, 1 item',
          isButton: true,
          hasExpandedState: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });
  });

  group('ExtraContentNotice', () {
    testWidgets('has its key and reads as its message', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, const ExtraContentNotice(message: 'Kept here.'));
      expect(
        tester.getSemantics(find.byKey(TestKeys.extraContentNotice)),
        matchesSemantics(label: 'Kept here.'),
      );
      handle.dispose();
    });
  });

  group('HomeScreen', () {
    for (final width in [390.0, 1000.0]) {
      testWidgets('puts extra items behind More (width $width)', (
        tester,
      ) async {
        _view(tester, width: width);
        await _pump(tester, _home(_topLevel));
        expect(find.byKey(TestKeys.topLevelTile('a')), findsOneWidget);
        expect(find.byKey(TestKeys.topLevelTile('old_a')), findsNothing);
        expect(find.text('More (1)'), findsOneWidget);
        await tester.ensureVisible(_toggle);
        await tester.tap(_toggle);
        await tester.pumpAndSettle();
        expect(find.byKey(TestKeys.topLevelTile('old_a')), findsOneWidget);
      });
    }

    testWidgets('shows no group without extras', (tester) async {
      await _pump(tester, _home(_topLevel.take(2).toList()));
      expect(_toggle, findsNothing);
    });

    testWidgets('shows only-extra items with no toggle', (tester) async {
      await _pump(tester, _home(_topLevel.skip(2).toList()));
      expect(_toggle, findsNothing);
      expect(find.byKey(TestKeys.topLevelTile('old_a')), findsOneWidget);
    });

    testWidgets('moreInitiallyExpanded opens it', (tester) async {
      await _pump(tester, _home(_topLevel, moreInitiallyExpanded: true));
      await tester.scrollUntilVisible(
        find.byKey(TestKeys.topLevelTile('old_a')),
        200,
      );
      expect(find.byKey(TestKeys.topLevelTile('old_a')), findsOneWidget);
    });
  });

  group('NavigationTagScreen', () {
    for (final width in [390.0, 1000.0]) {
      testWidgets('puts extra children behind More (width $width)', (
        tester,
      ) async {
        _view(tester, width: width);
        await _pump(tester, _tag(_children));
        expect(_child(const UserTarget.lecture('l1')), findsOneWidget);
        expect(_child(const UserTarget.series('s1')), findsOneWidget);
        expect(_child(const UserTarget.series('s1_old')), findsNothing);
        await tester.tap(_toggle);
        await tester.pumpAndSettle();
        expect(_child(const UserTarget.series('s1_old')), findsOneWidget);
      });
    }

    testWidgets('isExtra decides what goes behind More', (tester) async {
      await _pump(tester, _tag(_children, isExtra: (c) => c is LectureChild));
      expect(_child(const UserTarget.lecture('l1')), findsNothing);
      expect(_child(const UserTarget.series('s1_old')), findsOneWidget);
    });

    testWidgets('shows only-extra children with no toggle', (tester) async {
      await _pump(tester, _tag(_children.skip(2).toList()));
      expect(find.text('No content available'), findsNothing);
      expect(_toggle, findsNothing);
      expect(_child(const UserTarget.series('s1_old')), findsOneWidget);
    });

    testWidgets('no group without extras; empty says so', (tester) async {
      await _pump(tester, _tag(_children.take(2).toList()));
      expect(_toggle, findsNothing);
      await _pump(tester, _tag(const []));
      expect(find.text('No content available'), findsOneWidget);
    });

    testWidgets('keeps its expanded state when scrolled away (a list of '
        'slivers)', (tester) async {
      _view(tester, height: 300);
      final many = [
        for (var i = 0; i < 30; i++)
          NavigationChild.lecture(
            Lecture(id: 'x$i', title: 'Class $i', durationSeconds: 60),
          ),
        _children.last,
      ];
      await _pump(tester, _tag(many));
      await tester.scrollUntilVisible(_toggle, 300);
      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 5000));
      await tester.pumpAndSettle();
      expect(_toggle, findsNothing);
      await tester.scrollUntilVisible(
        _child(const UserTarget.series('s1_old')),
        300,
      );
      expect(_child(const UserTarget.series('s1_old')), findsOneWidget);
    });
  });

  group('SeriesScreen', () {
    testWidgets('counts and numbers main parts first, extras on from them', (
      tester,
    ) async {
      await _pump(tester, _seriesScreen(_lectures));
      expect(find.text('2 parts · 1 more'), findsOneWidget);
      expect(find.byKey(TestKeys.seriesLectureTile('p1_old')), findsNothing);
      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      final row = find.byKey(TestKeys.seriesLectureTile('p1_old'));
      expect(row, findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.text('3')),
        findsOneWidget,
      );
    });

    testWidgets('without extras: "N parts" and no group', (tester) async {
      await _pump(tester, _seriesScreen(_lectures.take(2).toList()));
      expect(find.text('2 parts'), findsOneWidget);
      expect(_toggle, findsNothing);
    });

    testWidgets('only extras: shown with no toggle', (tester) async {
      await _pump(tester, _seriesScreen(_lectures.skip(2).toList()));
      expect(_toggle, findsNothing);
      expect(find.byKey(TestKeys.seriesLectureTile('p1_old')), findsOneWidget);
    });

    testWidgets('shows the notice first', (tester) async {
      await _pump(
        tester,
        _seriesScreen(_lectures, notice: const ExtraContentNotice()),
      );
      final notice = tester.getTopLeft(find.byKey(TestKeys.extraContentNotice));
      final title = tester.getTopLeft(find.text('New Class'));
      expect(notice.dy, lessThan(title.dy));
    });
  });

  testWidgets('LectureScreen shows the notice', (tester) async {
    await _pump(
      tester,
      LectureScreen(
        lecture: const Lecture(id: 'l', title: 'A class', durationSeconds: 60),
        notice: const ExtraContentNotice(),
        onPlayPause: () {},
        onToggleFavorite: () {},
        onResourceTapped: (_) {},
      ),
    );
    expect(find.byKey(TestKeys.extraContentNotice), findsOneWidget);
  });
}
