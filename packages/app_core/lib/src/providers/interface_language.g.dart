// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interface_language.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The language the device asks for ([InterfaceLanguage.forDevice]), kept up
/// to date when its settings change.

@ProviderFor(DeviceLanguage)
final deviceLanguageProvider = DeviceLanguageProvider._();

/// The language the device asks for ([InterfaceLanguage.forDevice]), kept up
/// to date when its settings change.
final class DeviceLanguageProvider
    extends $NotifierProvider<DeviceLanguage, InterfaceLanguage> {
  /// The language the device asks for ([InterfaceLanguage.forDevice]), kept up
  /// to date when its settings change.
  DeviceLanguageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceLanguageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceLanguageHash();

  @$internal
  @override
  DeviceLanguage create() => DeviceLanguage();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InterfaceLanguage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InterfaceLanguage>(value),
    );
  }
}

String _$deviceLanguageHash() => r'8c03d0e9e9f1d337d9bd99614e0bf7cd5e666d94';

/// The language the device asks for ([InterfaceLanguage.forDevice]), kept up
/// to date when its settings change.

abstract class _$DeviceLanguage extends $Notifier<InterfaceLanguage> {
  InterfaceLanguage build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<InterfaceLanguage, InterfaceLanguage>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<InterfaceLanguage, InterfaceLanguage>,
              InterfaceLanguage,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The interface's language: the one chosen in Settings, else the device's.
/// Every app sets its `MaterialApp.locale` to it.

@ProviderFor(interfaceLanguage)
final interfaceLanguageProvider = InterfaceLanguageProvider._();

/// The interface's language: the one chosen in Settings, else the device's.
/// Every app sets its `MaterialApp.locale` to it.

final class InterfaceLanguageProvider
    extends
        $FunctionalProvider<
          InterfaceLanguage,
          InterfaceLanguage,
          InterfaceLanguage
        >
    with $Provider<InterfaceLanguage> {
  /// The interface's language: the one chosen in Settings, else the device's.
  /// Every app sets its `MaterialApp.locale` to it.
  InterfaceLanguageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'interfaceLanguageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$interfaceLanguageHash();

  @$internal
  @override
  $ProviderElement<InterfaceLanguage> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  InterfaceLanguage create(Ref ref) {
    return interfaceLanguage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InterfaceLanguage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InterfaceLanguage>(value),
    );
  }
}

String _$interfaceLanguageHash() => r'6915ae72479f75956c06391de65a295391a517b4';

/// The interface's words, for text made outside a widget (a content source's
/// folder names, an error). Widgets use `context.l10n`.

@ProviderFor(interfaceWords)
final interfaceWordsProvider = InterfaceWordsProvider._();

/// The interface's words, for text made outside a widget (a content source's
/// folder names, an error). Widgets use `context.l10n`.

final class InterfaceWordsProvider
    extends
        $FunctionalProvider<
          AppLocalizations,
          AppLocalizations,
          AppLocalizations
        >
    with $Provider<AppLocalizations> {
  /// The interface's words, for text made outside a widget (a content source's
  /// folder names, an error). Widgets use `context.l10n`.
  InterfaceWordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'interfaceWordsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$interfaceWordsHash();

  @$internal
  @override
  $ProviderElement<AppLocalizations> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppLocalizations create(Ref ref) {
    return interfaceWords(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLocalizations value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLocalizations>(value),
    );
  }
}

String _$interfaceWordsHash() => r'4e5048a7449fe888e8e3c171484391f9da17c6dc';
