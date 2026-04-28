import 'package:app_services/app_services.dart';
import 'package:app_shell/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:offline/offline.dart';
import 'package:supabase_core/supabase_core.dart';

import 'shaar_hayichud_app.dart';
import 'src/data_txt_parser.dart';
import 'src/shaar_hayichud_content_data_source.dart';

Future<void> bootstrapShaarHayichud() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.shaarhayichud.channel.audio',
    androidNotificationChannelName: 'Shaar HaYichud Audio',
    androidNotificationOngoing: true,
  );

  await initSupabase();

  final rawData = await rootBundle.loadString('assets/data.txt');
  final parsed = DataTxtParser().parse(rawData.split('\n'));
  final dataSource = ShaarHayichudContentDataSource(parsed);

  final userState = await LocalUserStateDataSource.init();
  await initOfflineHive();

  runApp(
    ProviderScope(
      overrides: [
        contentDataSourceProvider.overrideWithValue(dataSource),
        userStateDataSourceProvider.overrideWithValue(userState),
      ],
      child: const ShaarHayichudApp(),
    ),
  );
}
