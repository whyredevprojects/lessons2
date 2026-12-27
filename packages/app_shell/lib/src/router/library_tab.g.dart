// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_tab.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The shell's tabs, in order: the library, the app's own, then Progress
/// and Favorites. The one list the router's branches, the tab bar and the
/// start screen all follow.

@ProviderFor(libraryTabs)
final libraryTabsProvider = LibraryTabsProvider._();

/// The shell's tabs, in order: the library, the app's own, then Progress
/// and Favorites. The one list the router's branches, the tab bar and the
/// start screen all follow.

final class LibraryTabsProvider
    extends
        $FunctionalProvider<
          List<LibraryTab>,
          List<LibraryTab>,
          List<LibraryTab>
        >
    with $Provider<List<LibraryTab>> {
  /// The shell's tabs, in order: the library, the app's own, then Progress
  /// and Favorites. The one list the router's branches, the tab bar and the
  /// start screen all follow.
  LibraryTabsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryTabsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryTabsHash();

  @$internal
  @override
  $ProviderElement<List<LibraryTab>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<LibraryTab> create(Ref ref) {
    return libraryTabs(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<LibraryTab> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<LibraryTab>>(value),
    );
  }
}

String _$libraryTabsHash() => r'2f0c70460877d372d85d99e673c22a31efa7a810';
