// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auto_download_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// How much of a class must be heard (audio time) before it and the
/// classes after it are downloaded automatically. Tests shorten it.

@ProviderFor(autoDownloadThreshold)
final autoDownloadThresholdProvider = AutoDownloadThresholdProvider._();

/// How much of a class must be heard (audio time) before it and the
/// classes after it are downloaded automatically. Tests shorten it.

final class AutoDownloadThresholdProvider
    extends $FunctionalProvider<Duration, Duration, Duration>
    with $Provider<Duration> {
  /// How much of a class must be heard (audio time) before it and the
  /// classes after it are downloaded automatically. Tests shorten it.
  AutoDownloadThresholdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoDownloadThresholdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoDownloadThresholdHash();

  @$internal
  @override
  $ProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Duration create(Ref ref) {
    return autoDownloadThreshold(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Duration value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Duration>(value),
    );
  }
}

String _$autoDownloadThresholdHash() =>
    r'0bd234c50e3df1d0dc7c5e74b4d44a815ba1b548';

/// Automatic downloads: once enough of a class has been heard, downloads it
/// and the classes due after it, and removes the oldest automatic
/// downloads beyond the number kept. State: the ids it protects (the class
/// it last planned for and those after it).
///
/// Shells start it once, next to `restoreLast()`, and keep it alive with a
/// lasting `ref.listen` (a provider nothing listens to stops getting
/// updates). While the setting is off it only follows playback: it never
/// touches the download service. Not available where downloads aren't
/// managed (web).

@ProviderFor(AutoDownloadController)
final autoDownloadControllerProvider = AutoDownloadControllerProvider._();

/// Automatic downloads: once enough of a class has been heard, downloads it
/// and the classes due after it, and removes the oldest automatic
/// downloads beyond the number kept. State: the ids it protects (the class
/// it last planned for and those after it).
///
/// Shells start it once, next to `restoreLast()`, and keep it alive with a
/// lasting `ref.listen` (a provider nothing listens to stops getting
/// updates). While the setting is off it only follows playback: it never
/// touches the download service. Not available where downloads aren't
/// managed (web).
final class AutoDownloadControllerProvider
    extends $NotifierProvider<AutoDownloadController, Set<String>> {
  /// Automatic downloads: once enough of a class has been heard, downloads it
  /// and the classes due after it, and removes the oldest automatic
  /// downloads beyond the number kept. State: the ids it protects (the class
  /// it last planned for and those after it).
  ///
  /// Shells start it once, next to `restoreLast()`, and keep it alive with a
  /// lasting `ref.listen` (a provider nothing listens to stops getting
  /// updates). While the setting is off it only follows playback: it never
  /// touches the download service. Not available where downloads aren't
  /// managed (web).
  AutoDownloadControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoDownloadControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoDownloadControllerHash();

  @$internal
  @override
  AutoDownloadController create() => AutoDownloadController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$autoDownloadControllerHash() =>
    r'c5f98cb897a75df68a4f03d127f7299dcfa1a599';

/// Automatic downloads: once enough of a class has been heard, downloads it
/// and the classes due after it, and removes the oldest automatic
/// downloads beyond the number kept. State: the ids it protects (the class
/// it last planned for and those after it).
///
/// Shells start it once, next to `restoreLast()`, and keep it alive with a
/// lasting `ref.listen` (a provider nothing listens to stops getting
/// updates). While the setting is off it only follows playback: it never
/// touches the download service. Not available where downloads aren't
/// managed (web).

abstract class _$AutoDownloadController extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
