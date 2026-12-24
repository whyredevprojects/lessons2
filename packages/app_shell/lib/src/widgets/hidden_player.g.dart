// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hidden_player.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The open class pages whose own player is scrolled out of view, by class
/// id, each with what brings it back. A shell hides its mini player on the
/// playing class's page, except while that page is in here.

@ProviderFor(HiddenPlayers)
final hiddenPlayersProvider = HiddenPlayersProvider._();

/// The open class pages whose own player is scrolled out of view, by class
/// id, each with what brings it back. A shell hides its mini player on the
/// playing class's page, except while that page is in here.
final class HiddenPlayersProvider
    extends $NotifierProvider<HiddenPlayers, Map<String, VoidCallback>> {
  /// The open class pages whose own player is scrolled out of view, by class
  /// id, each with what brings it back. A shell hides its mini player on the
  /// playing class's page, except while that page is in here.
  HiddenPlayersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hiddenPlayersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hiddenPlayersHash();

  @$internal
  @override
  HiddenPlayers create() => HiddenPlayers();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, VoidCallback> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, VoidCallback>>(value),
    );
  }
}

String _$hiddenPlayersHash() => r'a013345b6ba7ae7b03d44a953c9c918071b10c6a';

/// The open class pages whose own player is scrolled out of view, by class
/// id, each with what brings it back. A shell hides its mini player on the
/// playing class's page, except while that page is in here.

abstract class _$HiddenPlayers extends $Notifier<Map<String, VoidCallback>> {
  Map<String, VoidCallback> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<Map<String, VoidCallback>, Map<String, VoidCallback>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<String, VoidCallback>, Map<String, VoidCallback>>,
              Map<String, VoidCallback>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
