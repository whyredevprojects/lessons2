import 'dart:typed_data';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart'
    show
        MemoryLanguageFilterStore,
        languageFilterStoreProvider,
        libraryConfigProvider;
import 'package:chassidus_archive/src/archive_library.dart';
import 'package:chassidus_archive/src/archive_notes.dart';
import 'package:chassidus_archive/src/archive_study_guide.dart';
import 'package:chassidus_archive/src/catalog_index.dart';
import 'package:chassidus_archive/src/sefarim_text.dart';
import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:class_notes/class_notes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_guide/study_guide.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';
import 'package:text_shell/text_shell_testing.dart';

import 'support/real_data.dart';

/// The study guides of the whole archive, and in the real reader.
void main() {
  Future<Uint8List> load(String path) async => realFile(path);

  final index = CatalogIndex(parseCatalog(realFile(catalogFile)));
  final sefarim = SefarimText(
    index,
    parseLibrary(realFile(contentsFile)),
    load,
  );
  final guides = ArchiveStudyGuides(sefarim, load);
  Recording classOf(String id) => index.catalog.recordings[index.byId[id]!];

  const tanya12 = 'tanya/likkutei_amarim:12';
  const shaar = 'shaar_hayichud_mitteler';
  bool isOwn(StudyIndexSeries s) => s.id.startsWith('guide.');

  group('every chapter', () {
    final source = guides.source();
    final guided = <String, List<StudyIndexSeries>>{};
    setUpAll(() async {
      for (final key in sefarim.library.chapterKeys) {
        final series = (await source.indexOf(key))!.series;
        if (series.isNotEmpty) guided[key] = series;
      }
    });

    test('how many have a guide', () {
      final byBook = <String, int>{};
      for (final key in guided.keys) {
        byBook.update(sefarim.bookOf(key).id, (n) => n + 1, ifAbsent: () => 1);
      }
      // Newer data may only add to these. They fell once, by 15 chapters, in
      // snapshot 1.20261228.1: their only guides were of classes on another
      // chapter, which turn to this one in passing.
      expect(byBook['tanya'], greaterThanOrEqualTo(54));
      expect(byBook['torah_or'], greaterThanOrEqualTo(80));
      expect(byBook['likkutei_torah'], greaterThanOrEqualTo(58));
      final classes = {
        for (final series in guided.values)
          for (final s in series)
            for (final l in s.chapters.single.lectures) l.id,
      };
      expect(classes.length, greaterThanOrEqualTo(2091));
      printOnFailure('$byBook, ${classes.length} classes');
    });

    test('a guide is one way through it, of one speaker, on its text', () {
      for (final MapEntry(key: key, value: series) in guided.entries) {
        expect(series.map((s) => s.id).toSet(), hasLength(series.length));
        for (final s in series.where((s) => !isOwn(s))) {
          final lectures = s.chapters.single.lectures;
          expect(lectures.length, inInclusiveRange(1, 8), reason: s.id);
          for (final l in lectures) {
            expect(sefarim.chaptersOfClass[l.id], contains(key));
            expect(SefarimText.shiurIdOf(classOf(l.id)), s.catalogSeriesId);
            expect(l.end, greaterThan(l.start), reason: '$key ${l.id}');
          }
        }
      }
    });

    test('the first guide of each reads, with nothing empty in it', () async {
      for (final MapEntry(key: key, value: series) in guided.entries) {
        if (isOwn(series.first)) continue;
        final entry = series.first.chapters.single;
        final guide = (await source.chapter(entry.path))!;
        final lines = {
          for (final g in chapterParagraphs(await sefarim.chapter(key)))
            for (final l in g.lines) l.id,
        };
        expect(guide.blocks, isNotEmpty, reason: key);
        for (final b in guide.blocks) {
          expect(b.text.trim(), isNotEmpty, reason: key);
          expect(b.kind, isNot(StudyGuideBlockKind.question));
        }
        for (final s in guide.sections) {
          expect(s.title.trim(), isNotEmpty, reason: key);
          for (final p in s.passages) {
            expect(lines, containsAll(p.lines), reason: key);
          }
        }
        expect(
          (await source.notices(entry.path)).keys,
          unorderedEquals([for (final l in entry.lectures) l.id]),
        );
      }
    });
  });

  group('the data\'s own guides', () {
    test('Shaar HaYichud has one on every chapter, and only there', () async {
      final source = guides.source();
      for (final key in sefarim.library.chapterKeys) {
        if (sefarim.guidesPackOf(key) == null) continue;
        expect(sefarim.bookOf(key).id, shaar);
      }
      for (var n = 1; n <= 54; n++) {
        final series = (await source.indexOf('$shaar:$n'))!.series;
        expect(series.first.teacher, contains('Walters'), reason: '$n');
        final used = <String>{};
        for (final s in series.where(isOwn)) {
          final entry = s.chapters.single;
          final guide = (await source.chapter(entry.path))!;
          expect(guide.sections, isNotEmpty, reason: '$n ${s.teacher}');
          expect(await source.notices(entry.path), isNotEmpty);
          used.addAll(entry.lectures.map((l) => l.id));
          if (entry.lectures.isEmpty) continue;
          expect(guide.hasTranslation, isTrue, reason: '$n ${s.teacher}');
          expect(guide.blocks, isNotEmpty, reason: '$n ${s.teacher}');
          for (final id in {
            ...used,
            for (final b in guide.blocks)
              for (final a in b.audio) a.lecture,
          }) {
            expect(classOf(id).audioUrl, isNotEmpty);
          }
        }
        // The notes on its classes don't make another.
        for (final s in series.where((s) => !isOwn(s))) {
          final ids = s.chapters.single.lectures.map((l) => l.id);
          expect(ids.where(used.contains), isEmpty, reason: '$n');
        }
      }
    });

    test('said to be by AI in the interface\'s language', () async {
      final hebrew = guides.source(
        words: lookupAppLocalizations(InterfaceLanguage.hebrew.locale),
      );
      final series = (await hebrew.indexOf('$shaar:3'))!.series.first;
      expect(startsInHebrew(series.teacher), isTrue);
      final notices = await hebrew.notices(series.chapters.single.path);
      expect(startsInHebrew(notices.values.first), isTrue);
    });
  });

  test('in the languages shown only, or all when none is in them', () async {
    Future<Set<SpokenLanguage?>> languages(SpokenLanguage only) async => {
      for (final s
          in (await guides
                  .source(
                    shows: (r) => r.language == null || r.language == only,
                  )
                  .indexOf(tanya12))!
              .series)
        for (final l in s.chapters.single.lectures) classOf(l.id).language,
    };
    expect(
      await languages(SpokenLanguage.hebrew),
      everyElement(anyOf(isNull, SpokenLanguage.hebrew)),
    );
    // Classes in English read the chapter, but none of them has notes.
    expect(
      await languages(SpokenLanguage.english),
      isNot(contains(SpokenLanguage.hebrew)),
    );
  });

  test('in the language the notes are read in', () async {
    final hebrew = guides.source(language: 'he');
    final path = (await hebrew.indexOf(tanya12))!
        .series
        .first
        .chapters
        .single
        .path;
    final guide = (await hebrew.chapter(path))!;
    expect(guideTextDirection(guide.blocks.first.text), TextDirection.rtl);
    expect(
      guideTextDirection((await hebrew.notices(path)).values.first),
      TextDirection.rtl,
    );
  });

  test('with names in the interface\'s language', () async {
    final hebrew = guides.source(
      words: lookupAppLocalizations(InterfaceLanguage.hebrew.locale),
    );
    final series = (await hebrew.indexOf(tanya12))!.series.first;
    final guide = (await hebrew.chapter(series.chapters.single.path))!;
    expect(startsInHebrew(series.teacher), isTrue);
    expect(startsInHebrew(guide.title), isTrue);
    // The notes themselves are in their own language.
    expect(startsInHebrew(guide.blocks.first.text), isFalse);
  });

  group('in the reader', () {
    /// Shows [key], waiting for its files; the container is disposed after.
    Future<void> open(
      WidgetTester tester,
      String key,
      Future<void> Function(ProviderContainer c, Future<void> Function() settle)
      then, {
      String? teacher,
      String? playing,
      bool view = true,
      List<String>? languages,
    }) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        final settings = MemoryTextSettingsStore();
        await settings.write(TextSettings(preferredSeriesId: teacher));
        if (view) await settings.writeValue(studyGuideViewPref.key, true);
        final downloads = FakeDownloadService();
        final c = ProviderContainer(
          overrides: [
            ...textReaderOverrides(
              source: sefarim,
              settings: settings,
              layout: SefarimLayout(sefarim),
              plugins: archiveStudyGuide(
                guides,
                notes: ClassNotesPlugin(
                  source: ArchiveNotes(index, load),
                  languages: MemoryNotesLanguageStore(),
                ),
              ),
            ),
            ...sefarim.overrides,
            libraryConfigProvider.overrideWithValue(
              archiveLibrary(index.catalog, sefarim.books, plugins: const []),
            ),
            languageFilterStoreProvider.overrideWithValue(
              MemoryLanguageFilterStore(languages),
            ),
            contentDataSourceProvider.overrideWithValue(FakeContent()),
            playbackProvider.overrideWith(FakeReaderPlayback.new),
            downloadServiceProvider.overrideWithValue(downloads),
            userStateDataSourceProvider.overrideWithValue(
              FakeUserStateDataSource(),
            ),
            allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
          ],
        );
        Future<void> settle() async {
          for (var i = 0; i < 20; i++) {
            await Future<void>.delayed(const Duration(milliseconds: 50));
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        Future<void> play(String id) async => c
            .read(playbackProvider.notifier)
            .load(await c.read(contentDataSourceProvider).getLecture(id));
        if (playing != null) await play(playing);
        await tester.pumpWidget(ReaderTestApp(container: c, chapterKey: key));
        await settle();
        expect(tester.takeException(), isNull);
        try {
          await then(c, settle);
          expect(tester.takeException(), isNull);
        } finally {
          await tester.pumpWidget(const SizedBox());
          c.dispose();
        }
      });
    }

    GuideShown shown(ProviderContainer c, String key) =>
        c.read(studyGuideChoiceProvider(key)) as GuideShown;

    testWidgets('Tanya 12 with nothing picked has a guide, and says whose', (
      tester,
    ) async {
      await open(tester, tanya12, (c, _) async {
        final guide = shown(c, tanya12).guide;
        expect(find.byType(StudyGuidePane), findsOneWidget);
        expect(find.textContaining(guide.series.teacher), findsWidgets);
        expect(find.textContaining('written by AI'), findsWidgets);
        // The teacher whose classes the lines play is as it was.
        expect(
          c.read(readerTeacherProvider(tanya12))?.id,
          isNot(guide.series.catalogSeriesId),
        );
        // All of the chapter, in a few classes.
        expect(guide.entry.lectures.length, lessThanOrEqualTo(4));
      });
    });

    testWidgets('the teacher picked comes first', (tester) async {
      await open(tester, tanya12, teacher: 'sp.58', (c, _) async {
        expect(
          shown(c, tanya12).guide.series.catalogSeriesId,
          startsWith('sp.58.r.'),
        );
        expect(find.byType(StudyGuidePane), findsOneWidget);
      });
    });

    testWidgets('a guide of the data shows with its translation', (
      tester,
    ) async {
      const key = '$shaar:3';
      final series = (await tester.runAsync(
        () => guides.source().indexOf(key),
      ))!.series;
      for (final s in series.where(isOwn)) {
        final entry = s.chapters.single;
        final playing = entry.lectures.firstOrNull?.id;
        await open(tester, key, playing: playing, (c, settle) async {
          expect(shown(c, key).guide.series.id, s.id);
          expect(shown(c, key).playing, playing);
          final pane = tester.widget<StudyGuidePane>(
            find.byType(StudyGuidePane),
          );
          expect(
            pane.guide.sections.expand(
              (s) => s.passages.where((p) => p.hasTranslation),
            ),
            isNotEmpty,
          );
          expect(find.textContaining('written by AI'), findsWidgets);
          (c.read(playbackProvider.notifier) as FakeReaderPlayback).at(
            Duration(seconds: entry.lectures.first.start.round() + 60),
          );
          await settle();
          expect(c.read(studyNowProvider(key))?.block, isNotNull);
        });
      }
    });

    testWidgets('a guide of a chapter no class was recorded on', (
      tester,
    ) async {
      for (var n = 1; n <= 54; n++) {
        final key = '$shaar:$n';
        final series = (await tester.runAsync(
          () => guides.source().indexOf(key),
        ))!.series;
        for (final s in series.where(isOwn)) {
          if (s.chapters.single.lectures.isNotEmpty) continue;
          await open(tester, key, teacher: s.catalogSeriesId, (c, _) async {
            expect(find.byType(StudyGuidePane), findsOneWidget);
            expect(find.textContaining('written by AI'), findsWidgets);
          });
        }
      }
    });

    testWidgets('the class playing is followed in its own guide', (
      tester,
    ) async {
      // One of a series that teaches the chapter over and over.
      final series = (await tester.runAsync(
        () => guides.source().indexOf(tanya12),
      ))!.series;
      final id = series
          .lastWhere((s) => s.catalogSeriesId.startsWith('sp.58.'))
          .chapters
          .single
          .lectures
          .first
          .id;
      await open(tester, tanya12, playing: id, (c, settle) async {
        expect(shown(c, tanya12).playing, id);
        expect(shown(c, tanya12).guide.entry.lectureIndex(id), isNotNull);
        (c.read(playbackProvider.notifier) as FakeReaderPlayback).at(
          const Duration(minutes: 5),
        );
        await settle();
        expect(c.read(studyNowProvider(tanya12))?.block, isNotNull);
      });
    });

    testWidgets('a class without one never gets another teacher\'s', (
      tester,
    ) async {
      final without = sefarim
          .classesOn(tanya12, (_) => true)
          .firstWhere((r) => r.notesPack == null)
          .id;
      await open(tester, tanya12, playing: without, (c, _) async {
        final choice = c.read(studyGuideChoiceProvider(tanya12));
        expect((choice as NoGuide).reason, NoGuideReason.playingHasNone);
        expect(find.byType(StudyGuidePane), findsNothing);
      });
    });

    testWidgets('a class playing outside the languages shown is followed', (
      tester,
    ) async {
      final series = (await tester.runAsync(
        () => guides.source().indexOf(tanya12),
      ))!.series;
      final id = series.first.chapters.single.lectures.first.id;
      expect(classOf(id).language, SpokenLanguage.hebrew);
      await open(
        tester,
        tanya12,
        playing: id,
        languages: ['en'],
        (c, _) async => expect(shown(c, tanya12).playing, id),
      );
    });

    testWidgets('a chapter with none is the text alone', (tester) async {
      final key = sefarim.library.chapterKeys.firstWhere(
        (k) => sefarim.bookOf(k).id == 'rambam',
      );
      await open(tester, key, (c, _) async {
        final choice = c.read(studyGuideChoiceProvider(key));
        expect((choice as NoGuide).reason, NoGuideReason.none);
        expect(find.byType(StudyGuidePane), findsNothing);
        expect(
          studyGuideAvailability(englishWords, choice, byChapter: true),
          'None of the classes on this chapter has a study guide.',
        );
      });
    });

    testWidgets('off until the reader turns it on', (tester) async {
      await open(tester, tanya12, view: false, (c, settle) async {
        expect(find.byType(StudyGuidePane), findsNothing);
        // The switch, once the reading options are open, says that there is one.
        c.listen(studyGuideChoiceProvider(tanya12), (_, _) {});
        await settle();
        expect(c.read(studyGuideChoiceProvider(tanya12)), isA<GuideShown>());
      });
    });
  });
}
