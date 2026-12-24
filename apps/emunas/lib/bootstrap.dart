import 'package:app_services/app_services.dart';
import 'package:app_shell/app_shell.dart';
import 'package:class_notes/class_notes.dart';
import 'package:emunas_data/emunas_data.dart' as em;
import 'package:emunas_snapshot/emunas_snapshot.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline/offline.dart';

import 'emunas_app.dart';
import 'src/chapter_topics_source.dart';
import 'src/emunas_audio.dart';
import 'src/emunas_content_data_source.dart';
import 'src/emunas_library.dart';
import 'src/emunas_notes_source.dart';

Future<void> bootstrapEmunas() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'org.yrappdev.emunas.channel.audio',
    androidNotificationChannelName: 'Emunas Audio',
    androidNotificationOngoing: true,
    // Monochrome small icon; the launcher icon would render as a white blob.
    androidNotificationIcon: 'drawable/ic_stat_sefer',
  );

  final userState = await LocalUserStateDataSource.init();
  await initOfflineHive();

  // Everything but the audio is in the app: nothing is fetched or refreshed.
  final catalog = em.parseCatalog(await _asset(catalogAsset));
  final library = emunasLibrary(
    plugins: [
      ClassNotesPlugin(
        source: EmunasNotesSource(catalog),
        languages: await HiveNotesLanguageStore.open(),
      ),
    ],
  );

  runApp(
    ProviderScope(
      retry: appRetry,
      overrides: [
        contentDataSourceProvider.overrideWithValue(
          EmunasContentDataSource(catalog),
        ),
        userStateDataSourceProvider.overrideWithValue(userState),
        libraryConfigProvider.overrideWithValue(library),
        alternateAudioProvider.overrideWithValue(improvedAudio),
        lectureTopicsSourceProvider.overrideWithValue(
          ChapterTopicsSource(
            catalog,
            loadNotes: (id) async =>
                em.parseClassNotes(await _asset(notesAsset(id))),
          ),
        ),
      ],
      child: const EmunasApp(),
    ),
  );
}

Future<Uint8List> _asset(String key) async =>
    Uint8List.sublistView(await rootBundle.load(key));
