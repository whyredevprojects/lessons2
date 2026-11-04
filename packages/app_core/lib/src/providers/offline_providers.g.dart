// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether this platform manages downloads in the app. False on web, where
/// a download is a browser download the app can't track: every download
/// control and the Downloads page are hidden there. Pages must not watch
/// the other download providers when it is false.

@ProviderFor(downloadsSupported)
final downloadsSupportedProvider = DownloadsSupportedProvider._();

/// Whether this platform manages downloads in the app. False on web, where
/// a download is a browser download the app can't track: every download
/// control and the Downloads page are hidden there. Pages must not watch
/// the other download providers when it is false.

final class DownloadsSupportedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether this platform manages downloads in the app. False on web, where
  /// a download is a browser download the app can't track: every download
  /// control and the Downloads page are hidden there. Pages must not watch
  /// the other download providers when it is false.
  DownloadsSupportedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadsSupportedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadsSupportedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return downloadsSupported(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$downloadsSupportedHash() =>
    r'cf2dbb44c2ea40c48b67481b14ed42797f2131e6';

@ProviderFor(downloadRepository)
final downloadRepositoryProvider = DownloadRepositoryProvider._();

final class DownloadRepositoryProvider
    extends
        $FunctionalProvider<
          DownloadRepository,
          DownloadRepository,
          DownloadRepository
        >
    with $Provider<DownloadRepository> {
  DownloadRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadRepositoryHash();

  @$internal
  @override
  $ProviderElement<DownloadRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DownloadRepository create(Ref ref) {
    return downloadRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DownloadRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DownloadRepository>(value),
    );
  }
}

String _$downloadRepositoryHash() =>
    r'7a988a86fdf61f6b04ecc5e818b0400081888c33';

@ProviderFor(downloadSettingsRepository)
final downloadSettingsRepositoryProvider =
    DownloadSettingsRepositoryProvider._();

final class DownloadSettingsRepositoryProvider
    extends
        $FunctionalProvider<
          DownloadSettingsRepository,
          DownloadSettingsRepository,
          DownloadSettingsRepository
        >
    with $Provider<DownloadSettingsRepository> {
  DownloadSettingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadSettingsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadSettingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<DownloadSettingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DownloadSettingsRepository create(Ref ref) {
    return downloadSettingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DownloadSettingsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DownloadSettingsRepository>(value),
    );
  }
}

String _$downloadSettingsRepositoryHash() =>
    r'9309c21441c7eaa4c39e656c13d3a8ffde38f8bc';

@ProviderFor(downloadService)
final downloadServiceProvider = DownloadServiceProvider._();

final class DownloadServiceProvider
    extends
        $FunctionalProvider<DownloadService, DownloadService, DownloadService>
    with $Provider<DownloadService> {
  DownloadServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadServiceHash();

  @$internal
  @override
  $ProviderElement<DownloadService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DownloadService create(Ref ref) {
    return downloadService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DownloadService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DownloadService>(value),
    );
  }
}

String _$downloadServiceHash() => r'91c630b710c6ca6e88b305deb9d3068fe360bf84';

/// Where new downloads are saved, kept current: the picked folder, or both
/// null for app storage (always, where downloads are not supported or the
/// service offers no custom location). Read and changed only through here
/// and [DownloadService.pickLocation] / [DownloadService.clearLocation].

@ProviderFor(downloadLocation)
final downloadLocationProvider = DownloadLocationProvider._();

/// Where new downloads are saved, kept current: the picked folder, or both
/// null for app storage (always, where downloads are not supported or the
/// service offers no custom location). Read and changed only through here
/// and [DownloadService.pickLocation] / [DownloadService.clearLocation].

final class DownloadLocationProvider
    extends
        $FunctionalProvider<
          AsyncValue<DownloadLocation>,
          DownloadLocation,
          Stream<DownloadLocation>
        >
    with $FutureModifier<DownloadLocation>, $StreamProvider<DownloadLocation> {
  /// Where new downloads are saved, kept current: the picked folder, or both
  /// null for app storage (always, where downloads are not supported or the
  /// service offers no custom location). Read and changed only through here
  /// and [DownloadService.pickLocation] / [DownloadService.clearLocation].
  DownloadLocationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadLocationProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadLocationHash();

  @$internal
  @override
  $StreamProviderElement<DownloadLocation> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<DownloadLocation> create(Ref ref) {
    return downloadLocation(ref);
  }
}

String _$downloadLocationHash() => r'826226d9683aed19cf2a4681bb9e799ab4a62de6';

/// The size in bytes of [lectureId]'s finished download, or null when it
/// can't be measured (see [DownloadService.fileSize]).

@ProviderFor(downloadFileSize)
final downloadFileSizeProvider = DownloadFileSizeFamily._();

/// The size in bytes of [lectureId]'s finished download, or null when it
/// can't be measured (see [DownloadService.fileSize]).

final class DownloadFileSizeProvider
    extends $FunctionalProvider<AsyncValue<int?>, int?, FutureOr<int?>>
    with $FutureModifier<int?>, $FutureProvider<int?> {
  /// The size in bytes of [lectureId]'s finished download, or null when it
  /// can't be measured (see [DownloadService.fileSize]).
  DownloadFileSizeProvider._({
    required DownloadFileSizeFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'downloadFileSizeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$downloadFileSizeHash();

  @override
  String toString() {
    return r'downloadFileSizeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<int?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int?> create(Ref ref) {
    final argument = this.argument as String;
    return downloadFileSize(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DownloadFileSizeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$downloadFileSizeHash() => r'e6362617ef4e05a70284d4c21356e809320f4256';

/// The size in bytes of [lectureId]'s finished download, or null when it
/// can't be measured (see [DownloadService.fileSize]).

final class DownloadFileSizeFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<int?>, String> {
  DownloadFileSizeFamily._()
    : super(
        retry: null,
        name: r'downloadFileSizeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The size in bytes of [lectureId]'s finished download, or null when it
  /// can't be measured (see [DownloadService.fileSize]).

  DownloadFileSizeProvider call(String lectureId) =>
      DownloadFileSizeProvider._(argument: lectureId, from: this);

  @override
  String toString() => r'downloadFileSizeProvider';
}

/// **Raw**: every record, automatic downloads included. The UI reads
/// [visibleDownloadsProvider] / [downloadIndexProvider] instead, so
/// automatic downloads never show. Tests feed download state by overriding
/// this one.

@ProviderFor(allDownloads)
final allDownloadsProvider = AllDownloadsProvider._();

/// **Raw**: every record, automatic downloads included. The UI reads
/// [visibleDownloadsProvider] / [downloadIndexProvider] instead, so
/// automatic downloads never show. Tests feed download state by overriding
/// this one.

final class AllDownloadsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DownloadedLecture>>,
          List<DownloadedLecture>,
          Stream<List<DownloadedLecture>>
        >
    with
        $FutureModifier<List<DownloadedLecture>>,
        $StreamProvider<List<DownloadedLecture>> {
  /// **Raw**: every record, automatic downloads included. The UI reads
  /// [visibleDownloadsProvider] / [downloadIndexProvider] instead, so
  /// automatic downloads never show. Tests feed download state by overriding
  /// this one.
  AllDownloadsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allDownloadsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allDownloadsHash();

  @$internal
  @override
  $StreamProviderElement<List<DownloadedLecture>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<DownloadedLecture>> create(Ref ref) {
    return allDownloads(ref);
  }
}

String _$allDownloadsHash() => r'ec583265899e7c0a729dab1c9f2041e05cdfa484';

/// The user's downloads (finished or in progress), without automatic ones:
/// what the Downloads page lists.

@ProviderFor(visibleDownloads)
final visibleDownloadsProvider = VisibleDownloadsProvider._();

/// The user's downloads (finished or in progress), without automatic ones:
/// what the Downloads page lists.

final class VisibleDownloadsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DownloadedLecture>>,
          AsyncValue<List<DownloadedLecture>>,
          AsyncValue<List<DownloadedLecture>>
        >
    with $Provider<AsyncValue<List<DownloadedLecture>>> {
  /// The user's downloads (finished or in progress), without automatic ones:
  /// what the Downloads page lists.
  VisibleDownloadsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleDownloadsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleDownloadsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<DownloadedLecture>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<DownloadedLecture>> create(Ref ref) {
    return visibleDownloads(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<DownloadedLecture>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<DownloadedLecture>>>(
        value,
      ),
    );
  }
}

String _$visibleDownloadsHash() => r'93f06da1ce140fb1270f4036d9d3c1f3027b1371';

/// The automatic downloads (finished or in progress): for the automatic
/// downloads settings (their count, removing them). Empty where downloads
/// are not supported.

@ProviderFor(autoDownloadRecords)
final autoDownloadRecordsProvider = AutoDownloadRecordsProvider._();

/// The automatic downloads (finished or in progress): for the automatic
/// downloads settings (their count, removing them). Empty where downloads
/// are not supported.

final class AutoDownloadRecordsProvider
    extends
        $FunctionalProvider<
          List<DownloadedLecture>,
          List<DownloadedLecture>,
          List<DownloadedLecture>
        >
    with $Provider<List<DownloadedLecture>> {
  /// The automatic downloads (finished or in progress): for the automatic
  /// downloads settings (their count, removing them). Empty where downloads
  /// are not supported.
  AutoDownloadRecordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoDownloadRecordsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoDownloadRecordsHash();

  @$internal
  @override
  $ProviderElement<List<DownloadedLecture>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<DownloadedLecture> create(Ref ref) {
    return autoDownloadRecords(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<DownloadedLecture> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<DownloadedLecture>>(value),
    );
  }
}

String _$autoDownloadRecordsHash() =>
    r'78851d625e9d6e5bddbf5a7130bd28bcddee1674';

/// The user's download records (finished or in progress) by lecture id: the
/// one place lists and bulk actions read download state from. Widgets
/// `select` their own id from it. Automatic downloads are left out, so a
/// class with one shows as not downloaded and its Download makes it the
/// user's. Empty while loading, on error and where downloads are not
/// supported.

@ProviderFor(downloadIndex)
final downloadIndexProvider = DownloadIndexProvider._();

/// The user's download records (finished or in progress) by lecture id: the
/// one place lists and bulk actions read download state from. Widgets
/// `select` their own id from it. Automatic downloads are left out, so a
/// class with one shows as not downloaded and its Download makes it the
/// user's. Empty while loading, on error and where downloads are not
/// supported.

final class DownloadIndexProvider
    extends
        $FunctionalProvider<
          Map<String, DownloadedLecture>,
          Map<String, DownloadedLecture>,
          Map<String, DownloadedLecture>
        >
    with $Provider<Map<String, DownloadedLecture>> {
  /// The user's download records (finished or in progress) by lecture id: the
  /// one place lists and bulk actions read download state from. Widgets
  /// `select` their own id from it. Automatic downloads are left out, so a
  /// class with one shows as not downloaded and its Download makes it the
  /// user's. Empty while loading, on error and where downloads are not
  /// supported.
  DownloadIndexProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadIndexProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadIndexHash();

  @$internal
  @override
  $ProviderElement<Map<String, DownloadedLecture>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, DownloadedLecture> create(Ref ref) {
    return downloadIndex(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, DownloadedLecture> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, DownloadedLecture>>(
        value,
      ),
    );
  }
}

String _$downloadIndexHash() => r'20409bf836af4684387592cc59514a279006ddfe';

/// How many downloads are queued or running (the Downloads badge).

@ProviderFor(activeDownloadCount)
final activeDownloadCountProvider = ActiveDownloadCountProvider._();

/// How many downloads are queued or running (the Downloads badge).

final class ActiveDownloadCountProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// How many downloads are queued or running (the Downloads badge).
  ActiveDownloadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeDownloadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeDownloadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return activeDownloadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$activeDownloadCountHash() =>
    r'e17310d17c5c46df2132aa05ddb6c2e6eeb7dc5e';
