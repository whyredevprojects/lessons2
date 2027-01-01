import 'dart:async';

import 'package:ai_goals/ai_goals.dart';
import 'package:account/account.dart';
import 'package:app_data/app_data.dart';
import 'package:app_services/app_services.dart';
import 'package:app_shell/app_shell.dart';
import 'package:class_notes/class_notes.dart';
import 'package:class_search/class_search.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goals/goals.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:l10n/l10n.dart' show InterfaceLanguage;
import 'package:material_ui/material_ui.dart';
import 'package:offline/offline.dart';
import 'package:playlists/playlists.dart';
import 'package:text_goals/text_goals.dart';
import 'package:text_shell/text_shell.dart';

import 'archive_app.dart';
import 'src/archive_content.dart';
import 'src/archive_data.dart';
import 'src/archive_library.dart';
import 'src/archive_notes.dart';
import 'src/archive_search.dart';
import 'src/archive_study_guide.dart';
import 'src/archive_theme.dart';
import 'src/catalog_index.dart';
import 'src/sefarim_text.dart';

Future<void> bootstrapArchive() async {
  WidgetsFlutterBinding.ensureInitialized();
  useBundledFontsOnly();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.torahlearningtools.archive.audio',
    androidNotificationChannelName: appName,
    androidNotificationOngoing: true,
    // Monochrome small icon; the launcher icon would render as a white blob.
    androidNotificationIcon: 'drawable/ic_stat_sefer',
  );

  final userState = await LocalUserStateDataSource.init();
  await initOfflineHive();

  final goals = await HiveGoalStore.open();
  final marks = await HiveChapterMarksStore.open();
  final languages = await HiveLanguageFilterStore.open();
  final playlists = await HivePlaylistStore.open();
  final account = await AccountStore.open(
    SavedData(
      user: userState,
      goals: goals,
      marks: marks,
      languages: languages,
    ),
  );

  // Everything but the audio and the search inside classes is kept on the
  // device, once it was downloaded.
  final data = AppData(archiveData(), store: await DataStore.open());
  var contents = await data.open();
  if (contents == null) {
    final appearance = AppearanceMode.fromName(
      userState.appSettings.appearance,
    );
    final (:theme, :darkTheme) = archiveThemes(appearance);
    runApp(
      FirstDownloadApp(
        title: appName,
        icon: const ArchiveIcon(size: 96),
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
  final (:catalog, :books) = contents;
  final index = CatalogIndex(catalog);
  final sefarim = SefarimText(index, books, data.load);
  final seen = PagesSeen();
  final notes = ClassNotesPlugin(
    source: ArchiveNotes(index, data.load),
    languages: await HiveNotesLanguageStore.open(),
  );

  final names = CatalogNames(index);
  final meaning = MeaningSearch(searchServer);

  runApp(
    ProviderScope(
      retry: appRetry,
      overrides: [
        languageFilterStoreProvider.overrideWithValue(languages),
        contentDataSourceProvider.overrideWith(
          (ref) => ArchiveContent(
            index,
            seen,
            words: ref.watch(interfaceWordsProvider),
            hidden: ref.watch(hiddenLanguagesProvider),
          ),
        ),
        userStateDataSourceProvider.overrideWithValue(userState),
        ...accountOverrides(
          store: account,
          api: AccountApi.forApp('archive'),
          name: appName,
          privacy: PrivacyPolicyButton(privacyPolicy),
        ),
        libraryConfigProvider.overrideWithValue(
          archiveLibrary(
            catalog,
            books,
            plugins: [SefarimPlugin(sefarim), notes],
          ),
        ),
        classSearchSourceProvider.overrideWith(
          (ref) => ArchiveSearch(
            ref.watch(contentDataSourceProvider) as ArchiveContent,
            names: names,
            meaning: meaning,
          ),
        ),
        classAnswersProvider.overrideWith(
          (ref) => ArchiveAnswers(
            ref.watch(contentDataSourceProvider) as ArchiveContent,
            MeaningAnswers(
              searchServer,
              token: ref.watch(accountTokenProvider),
            ),
            openSignIn: openSignIn,
          ),
        ),
        ...playlistOverrides(
          store: playlists,
          source: (ref) => archivePlaylists(
            ref.watch(contentDataSourceProvider) as ArchiveContent,
            token: ref.watch(accountTokenProvider),
            openSignIn: openSignIn,
          ),
          classesUnder: (ref) {
            final content =
                ref.watch(contentDataSourceProvider) as ArchiveContent;
            return (page) async => [
              for (final c in content.classesUnder(page))
                (id: c.id, seconds: c.seconds),
            ];
          },
        ),
        ...aiGoalsOverrides(
          (ref) => archiveGoals(
            ref.watch(contentDataSourceProvider) as ArchiveContent,
            token: ref.watch(accountTokenProvider),
            openSignIn: openSignIn,
          ),
        ),
        ...goalsOverrides(
          store: goals,
          note: accountGoalsNote,
          maker: aiGoalMaker,
          kinds: const [ClassGoals(), ChapterGoals()],
          classesUnder: (ref) {
            final content =
                ref.watch(contentDataSourceProvider) as ArchiveContent;
            return (page) async => [
              for (final c in content.classesUnder(page))
                GoalItem(c.id, seconds: c.seconds),
            ];
          },
        ),
        ...textReaderOverrides(
          source: sefarim,
          settings: await HiveTextSettingsStore.open(),
          layout: SefarimLayout(sefarim),
          plugins: [
            TextGoalsPlugin(
              marks: marks,
              classesOfChapter: sefarim.classesOfChapter,
            ),
            ...archiveStudyGuide(
              ArchiveStudyGuides(sefarim, data.load),
              notes: notes,
            ),
          ],
        ),
        ...sefarim.overrides,
      ],
      child: AccountHost(
        router: appRouterProvider,
        child: ClassLinkHost(child: ArchiveApp(download: data.progress)),
      ),
    ),
  );
  unawaited(data.keepUpToDate());
}
