import 'package:app_shell/app_shell.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:text_shell/text_shell.dart';

class ShaarHayichudApp extends ConsumerWidget {
  const ShaarHayichudApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(textRouterProvider);
    final themes = textShellThemes(ref.watch(appearanceModeProvider));
    return MaterialApp.router(
      title: 'Shaar HaYichud',
      locale: ref.watch(interfaceLanguageProvider).locale,
      supportedLocales: [for (final l in InterfaceLanguage.values) l.locale],
      localizationsDelegates: interfaceDelegates,
      theme: themes.theme,
      darkTheme: themes.darkTheme,
      themeMode: themes.themeMode,
      routerConfig: router,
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
