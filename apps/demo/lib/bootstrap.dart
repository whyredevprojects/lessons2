import 'package:app_services/app_services.dart';
import 'package:app_shell/app_shell.dart';
import 'package:data_mock/data_mock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Override is a sealed class in riverpod 3.x that is not part of the public
// export list, but ProviderScope.overrides requires it. Import directly.
import 'package:flutter_riverpod/src/internals.dart' show Override;
import 'package:just_audio_background/just_audio_background.dart';
import 'package:offline/offline.dart';

import 'demo_app.dart';

/// Wires Hive + audio + providers and runs the app.
///
/// Both `main()` (production) and integration tests call this. Tests pass:
/// - [hivePath]: a sub-path under a tmp dir, isolating storage per test.
/// - [skipJustAudioBackground]: true — `JustAudioBackground.init` registers an
///   Android service binding that is unnecessary when `audioPlayerPortProvider`
///   is overridden with a fake. Skipping it also lets the integration_test
///   binding boot without service registration noise.
/// - [extraOverrides]: typically a fake `audioPlayerPortProvider` and
///   optionally a fake `audioSessionPortProvider`.
Future<void> bootstrapDemoApp({
  String? hivePath,
  bool skipJustAudioBackground = false,
  List<Override> extraOverrides = const [],
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!skipJustAudioBackground) {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.lectures.channel.audio',
      androidNotificationChannelName: 'Audio playback',
      androidNotificationOngoing: true,
    );
  }

  final userState = hivePath != null
      ? await LocalUserStateDataSource.initWithPath(hivePath)
      : await LocalUserStateDataSource.init();
  await initOfflineHive();

  runApp(
    ProviderScope(
      overrides: [
        contentDataSourceProvider.overrideWithValue(MockContentDataSource()),
        userStateDataSourceProvider.overrideWithValue(userState),
        ...extraOverrides,
      ],
      child: const DemoApp(),
    ),
  );
}
