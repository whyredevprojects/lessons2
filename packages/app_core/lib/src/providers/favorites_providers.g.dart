// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorites_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FavoritesNotifier)
final favoritesProvider = FavoritesNotifierProvider._();

final class FavoritesNotifierProvider
    extends $StreamNotifierProvider<FavoritesNotifier, List<FavoriteItem>> {
  FavoritesNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoritesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoritesNotifierHash();

  @$internal
  @override
  FavoritesNotifier create() => FavoritesNotifier();
}

String _$favoritesNotifierHash() => r'bfa028417b72c6a23d680b621bb83b24778e2834';

abstract class _$FavoritesNotifier extends $StreamNotifier<List<FavoriteItem>> {
  Stream<List<FavoriteItem>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<FavoriteItem>>, List<FavoriteItem>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<FavoriteItem>>, List<FavoriteItem>>,
              AsyncValue<List<FavoriteItem>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(isFavorited)
final isFavoritedProvider = IsFavoritedFamily._();

final class IsFavoritedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  IsFavoritedProvider._({
    required IsFavoritedFamily super.from,
    required UserTarget super.argument,
  }) : super(
         retry: null,
         name: r'isFavoritedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$isFavoritedHash();

  @override
  String toString() {
    return r'isFavoritedProvider'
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
    return isFavorited(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is IsFavoritedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$isFavoritedHash() => r'd308094a72b28ffb15c19b5091d5d9249550cf8d';

final class IsFavoritedFamily extends $Family
    with $FunctionalFamilyOverride<Stream<bool>, UserTarget> {
  IsFavoritedFamily._()
    : super(
        retry: null,
        name: r'isFavoritedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  IsFavoritedProvider call(UserTarget target) =>
      IsFavoritedProvider._(argument: target, from: this);

  @override
  String toString() => r'isFavoritedProvider';
}
