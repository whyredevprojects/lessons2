// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recent_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The chapters read, the latest first ([ReadingHistory]).

@ProviderFor(RecentlyRead)
final recentlyReadProvider = RecentlyReadProvider._();

/// The chapters read, the latest first ([ReadingHistory]).
final class RecentlyReadProvider
    extends $NotifierProvider<RecentlyRead, List<ReadChapter>> {
  /// The chapters read, the latest first ([ReadingHistory]).
  RecentlyReadProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentlyReadProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentlyReadHash();

  @$internal
  @override
  RecentlyRead create() => RecentlyRead();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ReadChapter> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ReadChapter>>(value),
    );
  }
}

String _$recentlyReadHash() => r'cf5d5bb83612a53ef568c871fdb8e926594c8949';

/// The chapters read, the latest first ([ReadingHistory]).

abstract class _$RecentlyRead extends $Notifier<List<ReadChapter>> {
  List<ReadChapter> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<ReadChapter>, List<ReadChapter>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<ReadChapter>, List<ReadChapter>>,
              List<ReadChapter>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The classes listened to that read the text, the latest first: app_core's
/// recents, with where each stopped in the text.

@ProviderFor(recentlyListened)
final recentlyListenedProvider = RecentlyListenedProvider._();

/// The classes listened to that read the text, the latest first: app_core's
/// recents, with where each stopped in the text.

final class RecentlyListenedProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ListenedClass>>,
          List<ListenedClass>,
          FutureOr<List<ListenedClass>>
        >
    with
        $FutureModifier<List<ListenedClass>>,
        $FutureProvider<List<ListenedClass>> {
  /// The classes listened to that read the text, the latest first: app_core's
  /// recents, with where each stopped in the text.
  RecentlyListenedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentlyListenedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentlyListenedHash();

  @$internal
  @override
  $FutureProviderElement<List<ListenedClass>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ListenedClass>> create(Ref ref) {
    return recentlyListened(ref);
  }
}

String _$recentlyListenedHash() => r'c768d0a3a6f43ac03e5e62ebfc0e87559182365f';
