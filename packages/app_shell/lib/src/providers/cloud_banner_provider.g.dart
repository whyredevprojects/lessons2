// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cloud_banner_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Stream that emits whether the cloud-backup banner has been permanently
/// dismissed. Stored in a dedicated `user_prefs` Hive box, separate from
/// [UserStateDataSource] concerns.

@ProviderFor(cloudBannerDismissed)
final cloudBannerDismissedProvider = CloudBannerDismissedProvider._();

/// Stream that emits whether the cloud-backup banner has been permanently
/// dismissed. Stored in a dedicated `user_prefs` Hive box, separate from
/// [UserStateDataSource] concerns.

final class CloudBannerDismissedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// Stream that emits whether the cloud-backup banner has been permanently
  /// dismissed. Stored in a dedicated `user_prefs` Hive box, separate from
  /// [UserStateDataSource] concerns.
  CloudBannerDismissedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cloudBannerDismissedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cloudBannerDismissedHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return cloudBannerDismissed(ref);
  }
}

String _$cloudBannerDismissedHash() =>
    r'6ce171a9888da90e343e4ef63b49f5d83ba9b42d';
