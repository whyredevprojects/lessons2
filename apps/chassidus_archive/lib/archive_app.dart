import 'package:app_data/app_data.dart';
import 'package:app_shell/app_shell.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'src/archive_library.dart' show appName;
import 'src/archive_theme.dart';

class ArchiveApp extends ConsumerWidget {
  const ArchiveApp({super.key, required this.download});

  /// Of the data that wasn't here when the app opened.
  final ValueListenable<DataProgress> download;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance = ref.watch(appearanceModeProvider);
    final (:theme, :darkTheme) = archiveThemes(appearance);
    return MaterialApp.router(
      title: appName,
      locale: ref.watch(interfaceLanguageProvider).locale,
      supportedLocales: [for (final l in InterfaceLanguage.values) l.locale],
      localizationsDelegates: interfaceDelegates,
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
          child: PlaybackErrorListener(
            child: DownloadStrip(
              progress: download,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}
