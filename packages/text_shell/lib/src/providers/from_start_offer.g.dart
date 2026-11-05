// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'from_start_offer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The [StartOffer] standing, shown as a button in the player area (the
/// site's "From start of class" button). It goes when taken, on the next
/// line tap, when another class is loaded, or, once playback has reached
/// the line, when playback is past [StartOffer.until] or before the offered
/// start; nothing else times it out.

@ProviderFor(FromStartOffer)
final fromStartOfferProvider = FromStartOfferProvider._();

/// The [StartOffer] standing, shown as a button in the player area (the
/// site's "From start of class" button). It goes when taken, on the next
/// line tap, when another class is loaded, or, once playback has reached
/// the line, when playback is past [StartOffer.until] or before the offered
/// start; nothing else times it out.
final class FromStartOfferProvider
    extends $NotifierProvider<FromStartOffer, StartOffer?> {
  /// The [StartOffer] standing, shown as a button in the player area (the
  /// site's "From start of class" button). It goes when taken, on the next
  /// line tap, when another class is loaded, or, once playback has reached
  /// the line, when playback is past [StartOffer.until] or before the offered
  /// start; nothing else times it out.
  FromStartOfferProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fromStartOfferProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fromStartOfferHash();

  @$internal
  @override
  FromStartOffer create() => FromStartOffer();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StartOffer? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StartOffer?>(value),
    );
  }
}

String _$fromStartOfferHash() => r'bd1ba9b4d9521eb81c4188bd32b5f4b21897dca5';

/// The [StartOffer] standing, shown as a button in the player area (the
/// site's "From start of class" button). It goes when taken, on the next
/// line tap, when another class is loaded, or, once playback has reached
/// the line, when playback is past [StartOffer.until] or before the offered
/// start; nothing else times it out.

abstract class _$FromStartOffer extends $Notifier<StartOffer?> {
  StartOffer? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<StartOffer?, StartOffer?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<StartOffer?, StartOffer?>,
              StartOffer?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
