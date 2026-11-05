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

String _$recentsNotifierHash() => r'7654737c3180ea14dd1eecef3fb09a3bf556889c';

abstract class _$RecentsNotifier extends $StreamNotifier<List<RecentItem>> {
  Stream<List<RecentItem>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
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
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(isRecent)
final isRecentProvider = IsRecentFamily._();

final class IsRecentProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  IsRecentProvider._({
    required IsRecentFamily super.from,
    required UserTarget super.argument,
  }) : super(
         retry: null,
         name: r'isRecentProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$isRecentHash();

  @override
  String toString() {
    return r'isRecentProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    final argument = this.argument as UserTarget;
    return isRecent(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is IsRecentProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$isRecentHash() => r'e5d24d033e4cc958bac1974f9a3c2827e2f6a8c6';

final class IsRecentFamily extends $Family
    with $FunctionalFamilyOverride<Stream<bool>, UserTarget> {
  IsRecentFamily._()
    : super(
        retry: null,
        name: r'isRecentProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  IsRecentProvider call(UserTarget target) =>
      IsRecentProvider._(argument: target, from: this);

  @override
  String toString() => r'isRecentProvider';
}
