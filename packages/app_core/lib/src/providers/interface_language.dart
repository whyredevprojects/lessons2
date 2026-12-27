import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app_settings_provider.dart';

part 'interface_language.g.dart';

/// The language the device asks for ([InterfaceLanguage.forDevice]), kept up
/// to date when its settings change.
@Riverpod(keepAlive: true)
class DeviceLanguage extends _$DeviceLanguage with WidgetsBindingObserver {
  @override
  InterfaceLanguage build() {
    final binding = WidgetsFlutterBinding.ensureInitialized()
      ..addObserver(this);
    ref.onDispose(() => binding.removeObserver(this));
    return InterfaceLanguage.forDevice(binding.platformDispatcher.locales);
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (locales != null) state = InterfaceLanguage.forDevice(locales);
  }
}

/// The interface's language: the one chosen in Settings, else the device's.
/// Every app sets its `MaterialApp.locale` to it.
@Riverpod(keepAlive: true)
InterfaceLanguage interfaceLanguage(Ref ref) =>
    InterfaceLanguage.byCode(
      ref.watch(appSettingsProvider.select((s) => s.language)),
    ) ??
    ref.watch(deviceLanguageProvider);

/// The interface's words, for text made outside a widget (a content source's
/// folder names, an error). Widgets use `context.l10n`.
@Riverpod(keepAlive: true)
AppLocalizations interfaceWords(Ref ref) =>
    lookupAppLocalizations(ref.watch(interfaceLanguageProvider).locale);
