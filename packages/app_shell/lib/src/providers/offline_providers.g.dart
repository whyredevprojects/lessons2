// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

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

String _$downloadServiceHash() => r'07411e12d477a4302debcf07a2daecc2e8c16867';

@ProviderFor(lectureDownload)
final lectureDownloadProvider = LectureDownloadFamily._();

final class LectureDownloadProvider
    extends
        $FunctionalProvider<
          AsyncValue<DownloadedLecture?>,
          DownloadedLecture?,
          Stream<DownloadedLecture?>
        >
    with
        $FutureModifier<DownloadedLecture?>,
        $StreamProvider<DownloadedLecture?> {
  LectureDownloadProvider._({
    required LectureDownloadFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'lectureDownloadProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$lectureDownloadHash();

  @override
  String toString() {
    return r'lectureDownloadProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<DownloadedLecture?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<DownloadedLecture?> create(Ref ref) {
    final argument = this.argument as String;
    return lectureDownload(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LectureDownloadProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lectureDownloadHash() => r'844ce21c1a810ddf06ffaea1a9f65c70d816626c';

final class LectureDownloadFamily extends $Family
    with $FunctionalFamilyOverride<Stream<DownloadedLecture?>, String> {
  LectureDownloadFamily._()
    : super(
        retry: null,
        name: r'lectureDownloadProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LectureDownloadProvider call(String lectureId) =>
      LectureDownloadProvider._(argument: lectureId, from: this);

  @override
  String toString() => r'lectureDownloadProvider';
}

@ProviderFor(allDownloads)
final allDownloadsProvider = AllDownloadsProvider._();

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
