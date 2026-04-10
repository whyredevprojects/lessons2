// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recents_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RecentsNotifier)
final recentsProvider = RecentsNotifierProvider._();

final class RecentsNotifierProvider
    extends $StreamNotifierProvider<RecentsNotifier, List<RecentItem>> {
  RecentsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentsNotifierHash();

  @$internal
  @override
  RecentsNotifier create() => RecentsNotifier();
}

String _$recentsNotifierHash() => r'd93e7234b310aa182ffc8ca0f832a7f0793dd322';

abstract class _$RecentsNotifier extends $StreamNotifier<List<RecentItem>> {
  Stream<List<RecentItem>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<RecentItem>>, List<RecentItem>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<RecentItem>>, List<RecentItem>>,
              AsyncValue<List<RecentItem>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
