// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'topics_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Where class topics come from. Null by default (no topics anywhere); an
/// app that has them overrides this.

@ProviderFor(lectureTopicsSource)
final lectureTopicsSourceProvider = LectureTopicsSourceProvider._();

/// Where class topics come from. Null by default (no topics anywhere); an
/// app that has them overrides this.

final class LectureTopicsSourceProvider
    extends
        $FunctionalProvider<
          LectureTopicsSource?,
          LectureTopicsSource?,
          LectureTopicsSource?
        >
    with $Provider<LectureTopicsSource?> {
  /// Where class topics come from. Null by default (no topics anywhere); an
  /// app that has them overrides this.
  LectureTopicsSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lectureTopicsSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lectureTopicsSourceHash();

  @$internal
  @override
  $ProviderElement<LectureTopicsSource?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LectureTopicsSource? create(Ref ref) {
    return lectureTopicsSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LectureTopicsSource? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LectureTopicsSource?>(value),
    );
  }
}

String _$lectureTopicsSourceHash() =>
    r'c844c622a67b98d262291cbd76d02e8568067134';

/// The topics of [lectureId], or null when the app has no topics source, the
/// class has none, or they could not be loaded. Not kept alive: a class
/// whose topics could not be loaded (offline) is asked again the next time
/// it is shown.

@ProviderFor(lectureTopics)
final lectureTopicsProvider = LectureTopicsFamily._();

/// The topics of [lectureId], or null when the app has no topics source, the
/// class has none, or they could not be loaded. Not kept alive: a class
/// whose topics could not be loaded (offline) is asked again the next time
/// it is shown.

final class LectureTopicsProvider
    extends
        $FunctionalProvider<
          AsyncValue<LectureTopics?>,
          LectureTopics?,
          FutureOr<LectureTopics?>
        >
    with $FutureModifier<LectureTopics?>, $FutureProvider<LectureTopics?> {
  /// The topics of [lectureId], or null when the app has no topics source, the
  /// class has none, or they could not be loaded. Not kept alive: a class
  /// whose topics could not be loaded (offline) is asked again the next time
  /// it is shown.
  LectureTopicsProvider._({
    required LectureTopicsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'lectureTopicsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$lectureTopicsHash();

  @override
  String toString() {
    return r'lectureTopicsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<LectureTopics?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LectureTopics?> create(Ref ref) {
    final argument = this.argument as String;
    return lectureTopics(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LectureTopicsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lectureTopicsHash() => r'f5cf4ffa512422f527702b75ea0f5b5afa12ddd6';

/// The topics of [lectureId], or null when the app has no topics source, the
/// class has none, or they could not be loaded. Not kept alive: a class
/// whose topics could not be loaded (offline) is asked again the next time
/// it is shown.

final class LectureTopicsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<LectureTopics?>, String> {
  LectureTopicsFamily._()
    : super(
        retry: null,
        name: r'lectureTopicsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The topics of [lectureId], or null when the app has no topics source, the
  /// class has none, or they could not be loaded. Not kept alive: a class
  /// whose topics could not be loaded (offline) is asked again the next time
  /// it is shown.

  LectureTopicsProvider call(String lectureId) =>
      LectureTopicsProvider._(argument: lectureId, from: this);

  @override
  String toString() => r'lectureTopicsProvider';
}
