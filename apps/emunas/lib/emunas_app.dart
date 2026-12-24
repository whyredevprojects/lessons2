import 'package:app_shell/app_shell.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'src/emunas_theme.dart';

class EmunasApp extends ConsumerWidget {
  const EmunasApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Emunas',
    theme: emunasTheme(Brightness.light),
    darkTheme: emunasTheme(Brightness.dark),
    themeMode: ref.watch(appearanceModeProvider).themeMode,
    routerConfig: ref.watch(appRouterProvider),
    debugShowCheckedModeBanner: false,
    builder: (context, child) {
      // The system bars follow the app's look, not the device's.
      final theme = Theme.of(context);
      final dark = theme.brightness == Brightness.dark;
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(
              systemNavigationBarColor: theme.colorScheme.surface,
              systemNavigationBarIconBrightness: dark
                  ? Brightness.light
                  : Brightness.dark,
            ),
        child: PlaybackErrorListener(child: child ?? const SizedBox.shrink()),
      );
    },
  );
}
