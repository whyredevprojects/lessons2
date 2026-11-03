// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reader_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A chapter's sections, flattened for display.

@ProviderFor(readerSections)
final readerSectionsProvider = ReaderSectionsFamily._();

/// A chapter's sections, flattened for display.

final class ReaderSectionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ReaderSection>>,
          List<ReaderSection>,
          FutureOr<List<ReaderSection>>
        >
    with
        $FutureModifier<List<ReaderSection>>,
        $FutureProvider<List<ReaderSection>> {
  /// A chapter's sections, flattened for display.
  ReaderSectionsProvider._({
    required ReaderSectionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'readerSectionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$readerSectionsHash();

  @override
  String toString() {
    return r'readerSectionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ReaderSection>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ReaderSection>> create(Ref ref) {
    final argument = this.argument as String;
    return readerSections(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderSectionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerSectionsHash() => r'2dbef393f6dc6098f693a13872ebf33b3caf7167';

/// A chapter's sections, flattened for display.

final class ReaderSectionsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ReaderSection>>, String> {
  ReaderSectionsFamily._()
    : super(
        retry: null,
        name: r'readerSectionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A chapter's sections, flattened for display.

  ReaderSectionsProvider call(String key) =>
      ReaderSectionsProvider._(argument: key, from: this);

  @override
  String toString() => r'readerSectionsProvider';
}

/// A chapter's alignment index prepared for the reader; null when no class
/// is aligned to it.

@ProviderFor(chapterFollowIndex)
final chapterFollowIndexProvider = ChapterFollowIndexFamily._();

/// A chapter's alignment index prepared for the reader; null when no class
/// is aligned to it.

final class ChapterFollowIndexProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChapterFollowIndex?>,
          ChapterFollowIndex?,
          FutureOr<ChapterFollowIndex?>
        >
    with
        $FutureModifier<ChapterFollowIndex?>,
        $FutureProvider<ChapterFollowIndex?> {
  /// A chapter's alignment index prepared for the reader; null when no class
  /// is aligned to it.
  ChapterFollowIndexProvider._({
    required ChapterFollowIndexFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chapterFollowIndexProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterFollowIndexHash();

  @override
  String toString() {
    return r'chapterFollowIndexProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ChapterFollowIndex?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ChapterFollowIndex?> create(Ref ref) {
    final argument = this.argument as String;
    return chapterFollowIndex(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterFollowIndexProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterFollowIndexHash() =>
    r'fee46efb42d4a87b9b86a37d211ab19e15657a1d';

/// A chapter's alignment index prepared for the reader; null when no class
/// is aligned to it.

final class ChapterFollowIndexFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ChapterFollowIndex?>, String> {
  ChapterFollowIndexFamily._()
    : super(
        retry: null,
        name: r'chapterFollowIndexProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A chapter's alignment index prepared for the reader; null when no class
  /// is aligned to it.

  ChapterFollowIndexProvider call(String key) =>
      ChapterFollowIndexProvider._(argument: key, from: this);

  @override
  String toString() => r'chapterFollowIndexProvider';
}

/// The follow-along span (current line ids) of the class in the player on
/// chapter [key], or null when none is current.
///
/// Notifies only when the span changes, not on every position tick: the
/// position is reduced to its span inside the `select`, and [spanAt]
/// returns the same [Span] instance while the position stays in it.

@ProviderFor(readerCurrentSpan)
final readerCurrentSpanProvider = ReaderCurrentSpanFamily._();

/// The follow-along span (current line ids) of the class in the player on
/// chapter [key], or null when none is current.
///
/// Notifies only when the span changes, not on every position tick: the
/// position is reduced to its span inside the `select`, and [spanAt]
/// returns the same [Span] instance while the position stays in it.

final class ReaderCurrentSpanProvider
    extends $FunctionalProvider<Span?, Span?, Span?>
    with $Provider<Span?> {
  /// The follow-along span (current line ids) of the class in the player on
  /// chapter [key], or null when none is current.
  ///
  /// Notifies only when the span changes, not on every position tick: the
  /// position is reduced to its span inside the `select`, and [spanAt]
  /// returns the same [Span] instance while the position stays in it.
  ReaderCurrentSpanProvider._({
    required ReaderCurrentSpanFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'readerCurrentSpanProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$readerCurrentSpanHash();

  @override
  String toString() {
    return r'readerCurrentSpanProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Span?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Span? create(Ref ref) {
    final argument = this.argument as String;
    return readerCurrentSpan(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Span? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Span?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderCurrentSpanProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerCurrentSpanHash() => r'39144da367f64a3da19498deb80dd2dc5e2a337b';

/// The follow-along span (current line ids) of the class in the player on
/// chapter [key], or null when none is current.
///
/// Notifies only when the span changes, not on every position tick: the
/// position is reduced to its span inside the `select`, and [spanAt]
/// returns the same [Span] instance while the position stays in it.

final class ReaderCurrentSpanFamily extends $Family
    with $FunctionalFamilyOverride<Span?, String> {
  ReaderCurrentSpanFamily._()
    : super(
        retry: null,
        name: r'readerCurrentSpanProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The follow-along span (current line ids) of the class in the player on
  /// chapter [key], or null when none is current.
  ///
  /// Notifies only when the span changes, not on every position tick: the
  /// position is reduced to its span inside the `select`, and [spanAt]
  /// returns the same [Span] instance while the position stays in it.

  ReaderCurrentSpanProvider call(String key) =>
      ReaderCurrentSpanProvider._(argument: key, from: this);

  @override
  String toString() => r'readerCurrentSpanProvider';
}

/// The class chosen on chapter [key]: the one in the player when it reads
/// this chapter (an index into its lectures), else null. It plays every line
/// it reads; other lines play another class.

@ProviderFor(readerSelectedClass)
final readerSelectedClassProvider = ReaderSelectedClassFamily._();

/// The class chosen on chapter [key]: the one in the player when it reads
/// this chapter (an index into its lectures), else null. It plays every line
/// it reads; other lines play another class.

final class ReaderSelectedClassProvider
    extends $FunctionalProvider<int?, int?, int?>
    with $Provider<int?> {
  /// The class chosen on chapter [key]: the one in the player when it reads
  /// this chapter (an index into its lectures), else null. It plays every line
  /// it reads; other lines play another class.
  ReaderSelectedClassProvider._({
    required ReaderSelectedClassFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'readerSelectedClassProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$readerSelectedClassHash();

  @override
  String toString() {
    return r'readerSelectedClassProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<int?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int? create(Ref ref) {
    final argument = this.argument as String;
    return readerSelectedClass(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderSelectedClassProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerSelectedClassHash() =>
    r'e5b5937abddb444c8707ce2f91bd70e2413da665';

/// The class chosen on chapter [key]: the one in the player when it reads
/// this chapter (an index into its lectures), else null. It plays every line
/// it reads; other lines play another class.

final class ReaderSelectedClassFamily extends $Family
    with $FunctionalFamilyOverride<int?, String> {
  ReaderSelectedClassFamily._()
    : super(
        retry: null,
        name: r'readerSelectedClassProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The class chosen on chapter [key]: the one in the player when it reads
  /// this chapter (an index into its lectures), else null. It plays every line
  /// it reads; other lines play another class.

  ReaderSelectedClassProvider call(String key) =>
      ReaderSelectedClassProvider._(argument: key, from: this);

  @override
  String toString() => r'readerSelectedClassProvider';
}
