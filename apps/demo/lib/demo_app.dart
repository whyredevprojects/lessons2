import 'package:app_shell/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme.dart';

class DemoApp extends ConsumerWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'CODEX',
      theme: buildCodexLightTheme(),
      darkTheme: buildCodexDarkTheme(),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) =>
          PlaybackErrorListener(child: child ?? const SizedBox.shrink()),
    );
  }
}
