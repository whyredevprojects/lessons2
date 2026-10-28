import 'dart:async';

import 'package:app_services/app_services.dart';
import 'package:app_shell/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:offline/offline.dart';

import 'shaar_hayichud_app.dart';
import 'src/catalog_loader.dart';
import 'src/shaar_hayichud_content_data_source.dart';

Future<void> bootstrapShaarHayichud() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.shaarhayichud.channel.audio',
    androidNotificationChannelName: 'Shaar HaYichud Audio',
    androidNotificationOngoing: true,
  );

  final userState = await LocalUserStateDataSource.init();
  await initOfflineHive();

  // Content comes from the published catalog. Startup never waits on the
  // network: use the last cached network copy, else the bundled snapshot,
  // then refresh the cache in the background for the next launch.
  final loader = CatalogLoader(
    bundled: await rootBundle.loadString('assets/catalog.json'),
    cache: await HiveCatalogCache.open(),
  );
  final dataSource = ShaarHayichudContentDataSource(loader.load());
  unawaited(loader.refresh());

  runApp(
    ProviderScope(
      retry: appRetry,
      overrides: [
        contentDataSourceProvider.overrideWithValue(dataSource),
        userStateDataSourceProvider.overrideWithValue(userState),
      ],
      child: const ShaarHayichudApp(),
    ),
  );
}
