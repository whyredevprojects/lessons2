import 'package:app_shell/app_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';

class DemoApp extends ConsumerWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Lecture App Demo',
      locale: ref.watch(interfaceLanguageProvider).locale,
      supportedLocales: [for (final l in InterfaceLanguage.values) l.locale],
      localizationsDelegates: interfaceDelegates,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.dark,
      ),
      // The demo has no paper palette; paper shows as light.
      themeMode: ref.watch(appearanceModeProvider).themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) =>
          PlaybackErrorListener(child: child ?? const SizedBox.shrink()),
    );
  }
}
