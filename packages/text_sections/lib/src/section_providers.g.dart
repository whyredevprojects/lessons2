// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'section_providers.dart';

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

/// Whether any chapter of the book has section labels: decides whether the
/// reading options offer to hide them (book-wide, so the option doesn't come
/// and go between chapters). Stops at the first labelled chapter.
///
/// A book with no labels loads every chapter to find that out (with a
/// published source, each also refreshes from the network, and an
/// unreachable chapter waits out its fetch timeout). An app that knows
/// declares it instead (`SectionedTextLayout(hasLabels: ...)`), which
/// overrides this.

@ProviderFor(bookHasLabels)
final bookHasLabelsProvider = BookHasLabelsProvider._();

/// Whether any chapter of the book has section labels: decides whether the
/// reading options offer to hide them (book-wide, so the option doesn't come
/// and go between chapters). Stops at the first labelled chapter.
///
/// A book with no labels loads every chapter to find that out (with a
/// published source, each also refreshes from the network, and an
/// unreachable chapter waits out its fetch timeout). An app that knows
/// declares it instead (`SectionedTextLayout(hasLabels: ...)`), which
/// overrides this.

final class BookHasLabelsProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether any chapter of the book has section labels: decides whether the
  /// reading options offer to hide them (book-wide, so the option doesn't come
  /// and go between chapters). Stops at the first labelled chapter.
  ///
  /// A book with no labels loads every chapter to find that out (with a
  /// published source, each also refreshes from the network, and an
  /// unreachable chapter waits out its fetch timeout). An app that knows
  /// declares it instead (`SectionedTextLayout(hasLabels: ...)`), which
  /// overrides this.
  BookHasLabelsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bookHasLabelsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bookHasLabelsHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return bookHasLabels(ref);
  }
}

String _$bookHasLabelsHash() => r'4316631fdd320d8028faed1ea4b81a9a3853d642';
