import 'package:flutter_test/flutter_test.dart';
import 'package:study_guide/study_guide.dart';

import 'fixtures.dart';

void main() {
  final public = parseStudyIndex(publicIndexJson());
  final advanced = parseStudyIndex(advancedIndexJson());
  List<String>? ids(StudyIndex? idx) => idx?.series.map((s) => s.id).toList();

  test('without the advanced series: the public index as it is', () {
    final tiers = StudyTiers(public: public, advanced: advanced);
    expect(identical(tiers.indexFor(withAdvanced: false), public), isTrue);
  });

  test('with them: the public series, then the advanced', () {
    final tiers = StudyTiers(public: public, advanced: advanced);
    expect(ids(tiers.indexFor(withAdvanced: true)), [
      'walters-original',
      'markel-advanced',
    ]);
    expect(ids(StudyIndex(series: tiers.advancedSeries)), ['markel-advanced']);
  });

  test('no advanced index (not published yet): the public one alone', () {
    final tiers = StudyTiers(public: public);
    expect(tiers.advancedSeries, isEmpty);
    expect(identical(tiers.indexFor(withAdvanced: true), public), isTrue);
  });

  test('a series in both is listed once, as public', () {
    final tiers = StudyTiers(public: public, advanced: public);
    expect(tiers.advancedSeries, isEmpty);
    expect(ids(tiers.indexFor(withAdvanced: true)), ['walters-original']);
  });

  test('the public index unreadable: the advanced series while shown, '
      'else none', () {
    final tiers = StudyTiers(advanced: advanced);
    expect(tiers.indexFor(withAdvanced: false), isNull);
    expect(ids(tiers.indexFor(withAdvanced: true)), ['markel-advanced']);
    expect(const StudyTiers().indexFor(withAdvanced: true), isNull);
  });
}
