import 'package:flutter_test/flutter_test.dart';
import 'package:study_guide/src/logic/block_timeline.dart';
import 'package:study_guide/src/logic/guide_focus.dart';

import 'fixtures.dart';

// Class 058 in chapter 9's guide: blocks 0 (7.5–59.22), 1 (160.5–196.16),
// 2 (197.54–216.56), 3 (216.94–268.45), 4 (268.8–338.32), 5 (1691.76–…).

void main() {
  final timeline = BlockTimeline(chapter09(), class058);

  GuideFocus focus(
    FocusTarget target,
    double start, {
    double? end,
    BlockTimeline? on,
  }) => focusOf(
    target,
    lecture: class058,
    start: start,
    end: end,
    timeline: on ?? timeline,
  );

  group('how long a play from the guide holds', () {
    test('a block: through its stretch, until the next block starts', () {
      final f = focus(const BlockFocus(1), 160.5, end: 196.16);
      expect(f.from, 160.5);
      expect(f.to, 197.54);
    });

    test('a block that ends where the next starts: until then', () {
      final f = focus(const BlockFocus(4), 268.8, end: 338.32);
      expect(f.to, 1691.76);
    });

    test('a block whose audio overlaps an earlier block\'s: its own', () {
      // Block 4 played from inside block 3's stretch: still block 4's own.
      final f = focus(const BlockFocus(4), 260, end: 338.32);
      expect(f.from, 260);
      expect(f.to, 1691.76);
    });

    test('the first of the class here: from its start (its intro)', () {
      final f = focus(const BlockFocus(0), 7.5, end: 59.22);
      expect(f.from, 0);
      expect(f.to, 160.5);
    });

    test('a "Start of class" row: from its start through the block', () {
      final f = focus(const BlockFocus(0), 0);
      expect(f.from, 0);
      expect(f.to, 160.5);
    });

    test('a phrase: through the block the class is on there', () {
      final f = focus(const PhraseFocus(1, 0, 3), 257.29, end: 268.45);
      expect(f.from, 257.29);
      expect(f.to, 268.8);
    });

    test('a section\'s title: through the block it starts in', () {
      final f = focus(const SectionFocus(0), 170);
      expect(f.from, 170);
      expect(f.to, 197.54);
    });

    test('the overview: its own audio', () {
      final f = focus(const OverviewFocus(), 300, end: 360);
      expect(f.from, 300);
      expect(f.to, 360);
    });

    test('no timeline: the item\'s own stretch', () {
      final none = BlockTimeline(chapter09(), 'not in the guide');
      final f = focus(const BlockFocus(1), 160.5, end: 196.16, on: none);
      expect(f.from, 160.5);
      expect(f.to, 196.16);
    });
  });

  group('the player moving', () {
    final f = focus(const BlockFocus(1), 160.5, end: 196.16);

    test('not known yet (loading, a seek on its way): unchanged', () {
      expect(f.at(class058, null), same(f));
      expect(f.at(null, null), same(f));
    });

    test('before landing, the old positions are ignored', () {
      expect(f.at(class058, 10), same(f));
      expect(f.at(class059, 170), same(f));
    });

    test('lands inside, a little early too', () {
      expect(f.at(class058, 160.2)?.landed, isTrue);
      expect(f.at(class058, 170)?.landed, isTrue);
    });

    test('landed: holds inside, ends once the class leaves it', () {
      final landed = f.at(class058, 160.5)!;
      expect(landed.at(class058, 190), same(landed));
      expect(landed.at(class058, null), same(landed));
      expect(landed.at(class058, 197.54), isNull);
      expect(landed.at(class058, 150), isNull);
      expect(landed.at(class059, 170), isNull);
      expect(landed.at(null, 170), isNull);
    });
  });
}
