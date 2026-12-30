import 'package:flutter/foundation.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'app_data.dart';

/// The whole app while it has nothing to open with: how the download goes,
/// and what it waits for.
class FirstDownloadApp extends StatelessWidget {
  const FirstDownloadApp({
    super.key,
    required this.title,
    required this.icon,
    required this.language,
    required this.theme,
    required this.darkTheme,
    required this.themeMode,
    required this.progress,
    required this.onRetry,
    this.returning = false,
  });

  final String title;
  final Widget icon;
  final InterfaceLanguage language;
  final ThemeData theme;
  final ThemeData darkTheme;
  final ThemeMode themeMode;
  final ValueListenable<DataProgress> progress;
  final VoidCallback onRetry;

  /// Someone who has saved things in the app, from when the data came with
  /// it: they are told that nothing is lost.
  final bool returning;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: title,
    locale: language.locale,
    supportedLocales: [for (final l in InterfaceLanguage.values) l.locale],
    localizationsDelegates: interfaceDelegates,
    theme: theme,
    darkTheme: darkTheme,
    themeMode: themeMode,
    debugShowCheckedModeBanner: false,
    // Not `home`: a navigator would put its own address in the place of the one
    // that the app is to open at.
    builder: (context, _) => Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ValueListenableBuilder(
                valueListenable: progress,
                builder: (context, now, _) => _body(context, now),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _body(BuildContext context, DataProgress now) {
    final words = context.l10n;
    final style = Theme.of(context).textTheme;
    final trouble = now.trouble;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 20,
      children: [
        icon,
        Text(title, style: style.headlineSmall, textAlign: TextAlign.center),
        // A browser gets it each time, mostly from what it kept.
        if (!kIsWeb && trouble != DataTrouble.oldApp)
          Text(
            returning ? '${words.dataOnce} ${words.dataKept}' : words.dataOnce,
            style: style.bodyLarge,
            textAlign: TextAlign.center,
          ),
        if (trouble == null) ...[
          LinearProgressIndicator(
            value: now.part,
            semanticsLabel: words.dataDownloading,
          ),
          Text(words.dataDownloading, textAlign: TextAlign.center),
        ] else ...[
          Semantics(
            liveRegion: true,
            child: Text(
              switch (trouble) {
                DataTrouble.offline => words.dataOffline,
                DataTrouble.server => words.dataServer,
                DataTrouble.noRoom => words.dataNoRoom,
                DataTrouble.oldApp => words.dataOldApp,
              },
              style: style.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          FilledButton.tonal(onPressed: onRetry, child: Text(words.dataTryNow)),
        ],
      ],
    );
  }
}
