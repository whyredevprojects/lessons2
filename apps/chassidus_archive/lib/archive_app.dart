import 'package:app_shell/app_shell.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'src/archive_library.dart' show appName;
import 'src/archive_theme.dart';

class ArchiveApp extends ConsumerWidget {
  const ArchiveApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance = ref.watch(appearanceModeProvider);
    final (:theme, :darkTheme) = archiveThemes(appearance);
    return MaterialApp.router(
      title: appName,
      theme: theme,
      darkTheme: darkTheme,
      themeMode: appearance.themeMode,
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
}
