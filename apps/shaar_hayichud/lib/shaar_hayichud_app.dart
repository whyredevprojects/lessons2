import 'package:app_shell/app_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:text_shell/text_shell.dart';

class ShaarHayichudApp extends ConsumerWidget {
  const ShaarHayichudApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(textRouterProvider);
    final theme = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: Colors.deepPurple,
    );
    return MaterialApp.router(
      title: 'Shaar HaYichud',
      theme: theme.copyWith(textTheme: textShellTextTheme(theme.textTheme)),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) =>
          PlaybackErrorListener(child: child ?? const SizedBox.shrink()),
    );
  }
}
