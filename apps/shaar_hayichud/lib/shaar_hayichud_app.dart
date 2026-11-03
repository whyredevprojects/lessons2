import 'package:app_shell/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:text_shell/text_shell.dart';

class ShaarHayichudApp extends ConsumerWidget {
  const ShaarHayichudApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(textRouterProvider);
    return MaterialApp.router(
      title: 'Shaar HaYichud',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) =>
          PlaybackErrorListener(child: child ?? const SizedBox.shrink()),
    );
  }
}
