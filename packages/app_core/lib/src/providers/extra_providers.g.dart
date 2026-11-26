// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'extra_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether [target] is effectively extra: it or an ancestor in its
/// `parentId` chain is marked `extra` (see `isTargetEffectivelyExtra`).

@ProviderFor(isEffectivelyExtra)
final isEffectivelyExtraProvider = IsEffectivelyExtraFamily._();

/// Whether [target] is effectively extra: it or an ancestor in its
/// `parentId` chain is marked `extra` (see `isTargetEffectivelyExtra`).

final class IsEffectivelyExtraProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether [target] is effectively extra: it or an ancestor in its
  /// `parentId` chain is marked `extra` (see `isTargetEffectivelyExtra`).
  IsEffectivelyExtraProvider._({
    required IsEffectivelyExtraFamily super.from,
    required UserTarget super.argument,
  }) : super(
         retry: null,
         name: r'isEffectivelyExtraProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$isEffectivelyExtraHash();

  @override
  String toString() {
    return r'isEffectivelyExtraProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    final argument = this.argument as UserTarget;
    return isEffectivelyExtra(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is IsEffectivelyExtraProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$isEffectivelyExtraHash() =>
    r'c53a1abb8ee4258174c0bd6073785e1e32485765';

/// Whether [target] is effectively extra: it or an ancestor in its
/// `parentId` chain is marked `extra` (see `isTargetEffectivelyExtra`).

final class IsEffectivelyExtraFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<bool>, UserTarget> {
  IsEffectivelyExtraFamily._()
    : super(
        retry: null,
        name: r'isEffectivelyExtraProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether [target] is effectively extra: it or an ancestor in its
  /// `parentId` chain is marked `extra` (see `isTargetEffectivelyExtra`).

  IsEffectivelyExtraProvider call(UserTarget target) =>
      IsEffectivelyExtraProvider._(argument: target, from: this);

  @override
  String toString() => r'isEffectivelyExtraProvider';
}

/// The key ([UserTarget.key]) of the extra child of [list] that holds the
/// loaded class, or null (see `extraChildContaining`). [list] null is the
/// home list. A page uses it to open its "More" group when the class being
/// played lives there.

@ProviderFor(playingInsideExtraOf)
final playingInsideExtraOfProvider = PlayingInsideExtraOfFamily._();

/// The key ([UserTarget.key]) of the extra child of [list] that holds the
/// loaded class, or null (see `extraChildContaining`). [list] null is the
/// home list. A page uses it to open its "More" group when the class being
/// played lives there.

final class PlayingInsideExtraOfProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  /// The key ([UserTarget.key]) of the extra child of [list] that holds the
  /// loaded class, or null (see `extraChildContaining`). [list] null is the
  /// home list. A page uses it to open its "More" group when the class being
  /// played lives there.
  PlayingInsideExtraOfProvider._({
    required PlayingInsideExtraOfFamily super.from,
    required UserTarget? super.argument,
  }) : super(
         retry: null,
         name: r'playingInsideExtraOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$playingInsideExtraOfHash();

  @override
  String toString() {
    return r'playingInsideExtraOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    final argument = this.argument as UserTarget?;
    return playingInsideExtraOf(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PlayingInsideExtraOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$playingInsideExtraOfHash() =>
    r'beee9d2077bf124a2ec03cfeb677130159f3dbff';

/// The key ([UserTarget.key]) of the extra child of [list] that holds the
/// loaded class, or null (see `extraChildContaining`). [list] null is the
/// home list. A page uses it to open its "More" group when the class being
/// played lives there.

final class PlayingInsideExtraOfFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<String?>, UserTarget?> {
  PlayingInsideExtraOfFamily._()
    : super(
        retry: null,
        name: r'playingInsideExtraOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The key ([UserTarget.key]) of the extra child of [list] that holds the
  /// loaded class, or null (see `extraChildContaining`). [list] null is the
  /// home list. A page uses it to open its "More" group when the class being
  /// played lives there.

  PlayingInsideExtraOfProvider call(UserTarget? list) =>
      PlayingInsideExtraOfProvider._(argument: list, from: this);

  @override
  String toString() => r'playingInsideExtraOfProvider';
}
