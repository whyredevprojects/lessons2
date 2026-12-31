import 'dart:async';

import 'package:account/account.dart';
import 'package:app_data/app_data.dart';
import 'package:app_services/app_services.dart';
import 'package:app_shell/app_shell.dart';
import 'package:class_notes/class_notes.dart' hide ClassNotes;
import 'package:class_search/class_search.dart';
import 'package:emunas_data/emunas_data.dart' show ClassNotes;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goals/goals.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:l10n/l10n.dart' show InterfaceLanguage;
import 'package:material_ui/material_ui.dart';
import 'package:offline/offline.dart';
import 'package:seforim_offline/seforim_offline.dart' show SeforimLibrary;
import 'package:text_goals/text_goals.dart';
import 'package:text_shell/text_shell.dart';

import 'emunas_app.dart';
import 'src/chapter_topics_source.dart';
import 'src/emunas_app_data.dart';
import 'src/emunas_audio.dart';
import 'src/emunas_content_data_source.dart';
import 'src/emunas_library.dart';
import 'src/emunas_notes_source.dart';
import 'src/emunas_search.dart';
import 'src/emunas_theme.dart';
import 'src/moment_search.dart';
import 'src/tanya_alignments.dart';
import 'src/tanya_chapters.dart';
import 'src/tanya_study_guide.dart';
import 'src/tanya_text.dart';

Future<void> bootstrapEmunas() async {
  WidgetsFlutterBinding.ensureInitialized();
  useBundledFontsOnly();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.emunas.app.channel.audio',
    androidNotificationChannelName: 'Emunas Audio',
    androidNotificationOngoing: true,
    // Monochrome small icon; the launcher icon would render as a white blob.
    androidNotificationIcon: 'drawable/ic_stat_sefer',
  );

  final userState = await LocalUserStateDataSource.init();
  await initOfflineHive();

  // The one language that was browsed before the filter goes on alone.
  final languages = await HiveLanguageFilterStore.open();
  if (userState.appSettings.areaId case final area?
      when languages.read() == null) {
    await languages.write([area]);
  }

  final goals = await HiveGoalStore.open();
  final marks = await HiveChapterMarksStore.open();
  final account = await AccountStore.open(
    SavedData(
      user: userState,
      goals: goals,
      marks: marks,
      languages: languages,
    ),
  );

  // Everything but the audio is kept on the device, once it was downloaded.
  final data = AppData(emunasData, store: await DataStore.open());
  var contents = await data.open();
  if (contents == null) {
    final appearance = AppearanceMode.fromName(
      userState.appSettings.appearance,
    );
    final (:theme, :darkTheme) = emunasThemes(appearance);
    runApp(
      FirstDownloadApp(
        title: 'Emunas',
        icon: const EmunasIcon(size: 96),
        language:
            InterfaceLanguage.byCode(userState.appSettings.language) ??
            InterfaceLanguage.forDevice(
              WidgetsBinding.instance.platformDispatcher.locales,
            ),
        theme: theme,
        darkTheme: darkTheme,
        themeMode: appearance.themeMode,
        progress: data.progress,
        onRetry: data.retry,
        returning:
            (await userState.getRecentItems()).isNotEmpty ||
            (await userState.getFavorites()).isNotEmpty ||
            goals.read().isNotEmpty,
      ),
    );
    contents = await data.download();
  }
  final (:catalog, :timings) = contents;
  Future<ClassNotes> notesOf(String classId) => loadNotes(data.load, classId);
  final notes = ClassNotesPlugin(
    source: EmunasNotesSource(catalog, loadNotes: notesOf),
    languages: await HiveNotesLanguageStore.open(),
  );
  final library = emunasLibrary(
    catalog,
    plugins: [TanyaTextPlugin(catalog), notes],
  );

  final names = CatalogNames(catalog);
  final moments = MomentSearch(searchServer);

  final tanya = TanyaTextSource(SeforimLibrary(rootBundle.loadString));
  final alignments = TanyaAlignments(catalog, timings);

  runApp(
    ProviderScope(
      retry: appRetry,
      overrides: [
        languageFilterStoreProvider.overrideWithValue(languages),
        contentDataSourceProvider.overrideWith(
          (ref) => EmunasContentDataSource(
            catalog,
            words: ref.watch(interfaceWordsProvider),
            hidden: ref.watch(hiddenLanguagesProvider),
          ),
        ),
        classSearchSourceProvider.overrideWith(
          (ref) => EmunasSearch(
            ref.watch(contentDataSourceProvider) as EmunasContentDataSource,
            names: names,
            server: moments,
          ),
        ),
        userStateDataSourceProvider.overrideWithValue(userState),
        ...accountOverrides(
          store: account,
          api: AccountApi.forApp('emunas'),
          name: 'Emunas',
          privacy: PrivacyPolicyButton(privacyPolicy),
        ),
        libraryConfigProvider.overrideWithValue(library),
        ...textReaderOverrides(
          source: tanya,
          settings: await HiveTextSettingsStore.open(),
          chapterName: (words) =>
              (key, _) => TanyaChapters.name(key, words),
          chapterMark: (key, _) => TanyaChapters.mark(key),
          seriesWording: tanyaSeriesWording,
          layout: TanyaLayout(tanya),
          plugins: [
            tanyaStudyGuide(
              TanyaStudyGuides(catalog, timings, loadNotes: notesOf),
              notes: notes,
              alignments: alignments,
            ),
            TanyaGuideLanguage(catalog, notes: notes, alignments: alignments),
            TextGoalsPlugin(marks: marks),
          ],
        ),
        ...alignments.overrides,
        // What a goal of the whole text is called.
        textShellTitleProvider.overrideWith(
          (ref) => tanyaName(ref.watch(interfaceWordsProvider)),
        ),
        ...goalsOverrides(
          store: goals,
          note: accountGoalsNote,
          kinds: const [ClassGoals(), ChapterGoals()],
        ),
        alternateAudioProvider.overrideWith(
          (ref) => improvedAudio(ref.watch(interfaceWordsProvider)),
        ),
        lectureTopicsSourceProvider.overrideWithValue(
          ChapterTopicsSource(catalog, loadNotes: notesOf),
        ),
      ],
      child: AccountHost(
        router: appRouterProvider,
        child: ClassLinkHost(child: EmunasApp(download: data.progress)),
      ),
    ),
  );
  unawaited(data.keepUpToDate());
}
