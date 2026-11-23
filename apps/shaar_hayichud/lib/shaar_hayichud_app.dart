import 'package:app_shell/app_shell.dart';
import 'package:feature_flags/feature_flags.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:text_shell/text_shell.dart';

import 'src/closed_beta_banner.dart';

class ShaarHayichudApp extends ConsumerWidget {
  const ShaarHayichudApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(textRouterProvider);
    final themes = textShellThemes(ref.watch(appearanceModeProvider));
    return MaterialApp.router(
      title: 'Shaar HaYichud',
      theme: themes.theme,
      darkTheme: themes.darkTheme,
      themeMode: themes.themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        // The system bars follow the app's look, not the device's.
        final theme = Theme.of(context);
        final dark = theme.brightness == Brightness.dark;
        final app = AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
              .copyWith(
                systemNavigationBarColor: theme.colorScheme.surface,
                systemNavigationBarIconBrightness: dark
                    ? Brightness.light
                    : Brightness.dark,
              ),
          child: PlaybackErrorListener(child: child ?? const SizedBox.shrink()),
        );
        // A constant: every build but the closed beta's and the previews'
        // compiles this out.
        if (studyBetaEnabled) return ClosedBetaBanner(child: app);
        return app;
      },
    );
  }
}
