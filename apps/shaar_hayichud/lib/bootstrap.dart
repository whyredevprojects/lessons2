import 'dart:async';

import 'package:account/account.dart';
import 'package:app_services/app_services.dart';
import 'package:app_shell/app_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goals/goals.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:offline/offline.dart';
import 'package:shaar_hayichud_snapshot/shaar_hayichud_snapshot.dart';
import 'package:study_guide/study_guide.dart';
import 'package:text_sections/text_sections.dart';
import 'package:text_goals/text_goals.dart';
import 'package:text_shell/text_shell.dart';

import 'shaar_hayichud_app.dart';
import 'src/about.dart';
import 'src/archive_app.dart';
import 'src/catalog_loader.dart';
import 'src/outline_topics_source.dart';
import 'src/shaar_hayichud_content_data_source.dart';

Future<void> bootstrapShaarHayichud() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.shaarhayichud.channel.audio',
    androidNotificationChannelName: 'Shaar HaYichud Audio',
    androidNotificationOngoing: true,
    // Monochrome small icon; the launcher icon would render as a white blob.
    androidNotificationIcon: 'drawable/ic_stat_gate',
  );

  final userState = await LocalUserStateDataSource.init();
  await initOfflineHive();

  final goals = await HiveGoalStore.open();
  final marks = await HiveChapterMarksStore.open();
  final account = await AccountStore.open(
    SavedData(user: userState, goals: goals, marks: marks),
  );

  // Content comes from the published catalog. Startup never waits on the
  // network: use the last cached network copy, else the bundled snapshot,
  // then refresh the cache in the background for the next launch.
  final loader = CatalogLoader(
    bundled: await rootBundle.loadString(snapshotAsset('catalog.json')),
    cache: await HiveCatalogCache.open(),
  );
  final dataSource = ShaarHayichudContentDataSource(loader.load());
  unawaited(loader.refresh());

  final archiveLinks = await ArchiveAppLinksLoader.open();
  final archivePage = archiveLinks.load().here;
  unawaited(archiveLinks.refresh());

  // The book: bundled text and alignment indexes, network copies cached.
  final textSource = PublishedTextSource(
    bundled: (path) async {
      // Only these folders are bundled (shaar_hayichud_snapshot); asking for anything else
      // would cost a failed asset request (a 404 on web).
      if (!path.startsWith('chapters/') &&
          !path.startsWith('alignments/chapters/')) {
        return null;
      }
      try {
        return await rootBundle.loadString(snapshotAsset(path));
      } on Object {
        return null;
      }
    },
    cache: await HiveTextCache.open(
      snapshot: await rootBundle
          .loadString(snapshotAsset('snapshot.txt'))
          .then<String?>((s) => s.trim(), onError: (Object _) => null),
    ),
  );
  final textSettings = await HiveTextSettingsStore.open();

  // The study guide: the public edition of the series whose teacher allowed
  // publication (/data/v1/study/). Cached in their own box.
  final plugins = [
    StudyGuidePlugin(
      source: PublishedStudySource(cache: await HiveStudyCache.open()),
    ),
    TextGoalsPlugin(marks: marks),
  ];

  runApp(
    ProviderScope(
      retry: appRetry,
      overrides: [
        contentDataSourceProvider.overrideWithValue(dataSource),
        userStateDataSourceProvider.overrideWithValue(userState),
        ...accountOverrides(
          store: account,
          api: AccountApi.forApp('shaar_hayichud'),
          name: 'Shaar HaYichud',
          privacy: PrivacyPolicyButton(privacyPolicy),
        ),
        libraryConfigProvider.overrideWithValue(
          LibraryConfig(
            onAbout: showShaarHayichudAbout,
            itemsActions: const [SetGoalAction()],
            tabs: [goalsTab()],
            menuItems: const [AccountMenuItem()],
            settingsItems: const [AccountSettingsItem()],
            fullPages: accountPages(),
          ),
        ),
        ...goalsOverrides(
          store: goals,
          note: accountGoalsNote,
          // The text comes first here.
          kinds: const [ChapterGoals(), ClassGoals()],
        ),
        lectureTopicsSourceProvider.overrideWith(
          (ref) => OutlineTopicsSource(
            textSource,
            ref.watch(interfaceWordsProvider),
          ),
        ),
        ...textShellOverrides(
          source: textSource,
          settings: textSettings,
          title: appName,
          homeNotice: archivePage == null
              ? null
              : ArchiveAppBanner(page: archivePage),
          // Labelled sections from the first chapter on: declared, so the
          // headings option never waits on a scan of the book.
          layout: const SectionedTextLayout(hasLabels: true),
          plugins: plugins,
        ),
      ],
      child: AccountHost(
        router: textRouterProvider,
        child: const ShaarHayichudApp(),
      ),
    ),
  );
}
