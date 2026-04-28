import 'package:app_services/app_services.dart';
import 'package:app_shell/app_shell.dart';
import 'package:data_supabase/data_supabase.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:offline/offline.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'shaar_hayichud_app.dart';
import 'src/data_txt_parser.dart';
import 'src/shaar_hayichud_content_data_source.dart';

// Compile-time constants — supply via --dart-define when building.
// Example: flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co
//                      --dart-define=SUPABASE_ANON_KEY=eyJ...
const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
const _appId = 'shaar_hayichud';

Future<void> bootstrapShaarHayichud() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.shaarhayichud.channel.audio',
    androidNotificationChannelName: 'Shaar HaYichud Audio',
    androidNotificationOngoing: true,
  );

  final rawData = await rootBundle.loadString('assets/data.txt');
  final parsed = DataTxtParser().parse(rawData.split('\n'));
  final dataSource = ShaarHayichudContentDataSource(parsed);

  final localUserState = await LocalUserStateDataSource.init();
  await initOfflineHive();

  UserStateDataSource userState = localUserState;

  if (_supabaseUrl.isNotEmpty && _supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(url: _supabaseUrl, anonKey: _supabaseAnonKey);
    userState = SyncingUserStateDataSource(
      local: localUserState,
      supabase: Supabase.instance.client,
      appId: _appId,
    );
  }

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
