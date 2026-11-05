import 'package:app_shell/app_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DemoApp extends ConsumerWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Lecture App Demo',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) =>
          PlaybackErrorListener(child: child ?? const SizedBox.shrink()),
    );
  }
}
