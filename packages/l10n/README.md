# l10n

The interface's words for every app here, in English and Hebrew.

```dart
Text(context.l10n.downloads);

MaterialApp.router(
  locale: ref.watch(interfaceLanguageProvider).locale, // app_core
  supportedLocales: [for (final l in InterfaceLanguage.values) l.locale],
  localizationsDelegates: interfaceDelegates,
);
```

The words are in `arb/`. After editing them, run `flutter gen-l10n` here and
commit what it writes.
