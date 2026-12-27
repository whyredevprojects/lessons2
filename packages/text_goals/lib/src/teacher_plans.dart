import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell.dart';

/// A class that reads a chapter.
final class ChapterClass {
  const ChapterClass({
    required this.id,
    required this.seriesId,
    required this.series,
    this.teacher,
    String? course,
    this.seconds = 0,
    this.apart = false,
  }) : course = course ?? seriesId;

  final String id;

  /// The series it is of in the reader's choice, and that series' name.
  final String seriesId;
  final String series;

  /// Whose series it is, where one teacher has several.
  final String? teacher;

  /// The classes it was given with. Someone who taught a sefer three times
  /// has three, and a learner goes through one of them.
  final String course;

  /// How long the class is; it may read other chapters too.
  final int seconds;

  /// Whether its teacher stands apart from the others: named first, and not
  /// counted beside them.
  final bool apart;

  /// The one teacher of several series, or the series.
  String get choice => teacher ?? seriesId;
}

/// The classes that read a chapter, in order.
typedef ClassesOfChapter = Future<List<ChapterClass>> Function(String key);

/// From the text's alignments; an app that knows its classes without
/// opening every chapter overrides it.
final classesOfChapterProvider = Provider<ClassesOfChapter>(
  (ref) => (key) async {
    final data = await ref.read(chapterAlignmentsProvider(key).future);
    if (data == null) return const [];
    final series = {for (final s in data.series) s.id: s};
    return [
      for (final l in data.lectures)
        ChapterClass(
          id: l.id,
          seriesId: l.seriesId,
          series: series[l.seriesId]?.title ?? l.series,
          teacher: series[l.seriesId]?.teacher,
          seconds: (l.durationSeconds ?? 0).round(),
        ),
    ];
  },
);

/// Going through chapters with one teacher: the classes to hear on each.
final class TeacherPlan {
  const TeacherPlan({
    required this.choice,
    required this.name,
    required this.classes,
    this.apart = false,
  });

  /// [ChapterClass.choice], which a goal keeps.
  final String choice;
  final String name;

  /// By chapter, for the chapters that the teacher has any on.
  final Map<String, List<ChapterClass>> classes;
  final bool apart;
}

/// The teachers of some chapters: those apart first, then who has classes on
/// the most of them.
///
/// Where a teacher gave several courses on the same chapter, a plan has only
/// the one that reaches the most of the chapters.
List<TeacherPlan> teacherPlans(Map<String, List<ChapterClass>> byChapter) {
  final byTeacher = <String, Map<String, List<ChapterClass>>>{};
  for (final MapEntry(key: chapter, value: classes) in byChapter.entries) {
    for (final c in classes) {
      ((byTeacher[c.choice] ??= {})[chapter] ??= []).add(c);
    }
  }
  final plans = [
    for (final MapEntry(key: choice, value: chapters) in byTeacher.entries)
      _plan(choice, chapters),
  ];
  // Ties stay in the order they are met in the text.
  final at = {for (final (i, p) in plans.indexed) p: i};
  return plans..sort((a, b) {
    if (a.apart != b.apart) return a.apart ? -1 : 1;
    final most = b.classes.length.compareTo(a.classes.length);
    return most != 0 ? most : at[a]!.compareTo(at[b]!);
  });
}

TeacherPlan _plan(String choice, Map<String, List<ChapterClass>> chapters) {
  final reach = <String, int>{};
  for (final classes in chapters.values) {
    for (final course in {for (final c in classes) c.course}) {
      reach[course] = (reach[course] ?? 0) + 1;
    }
  }
  final first = chapters.values.first.first;
  return TeacherPlan(
    choice: choice,
    name: first.series,
    apart: first.apart,
    classes: {
      for (final MapEntry(key: chapter, value: classes) in chapters.entries)
        chapter: () {
          var best = classes.first.course;
          for (final c in classes) {
            if (reach[c.course]! > reach[best]!) best = c.course;
          }
          return [
            for (final c in classes)
              if (c.course == best) c,
          ];
        }(),
    },
  );
}

/// The [teacherPlans] of chapters, by their keys as [chapterSet] joins them.
final teacherPlansProvider = FutureProvider.autoDispose
    .family<List<TeacherPlan>, String>((ref, set) async {
      final of = ref.watch(classesOfChapterProvider);
      final keys = set.split('\n');
      final classes = await Future.wait(keys.map(of));
      return teacherPlans({
        for (final (i, key) in keys.indexed) key: classes[i],
      });
    });

String chapterSet(Iterable<String> keys) => keys.join('\n');
