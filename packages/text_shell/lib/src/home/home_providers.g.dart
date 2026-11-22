// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A chapter's contents, as the app's layout sees its structure. Read per
/// row as the contents scroll, so no chapter is parsed before its row is
/// shown. Kept alive like [chapterProvider] (the text is kept anyway, and
/// rows scrolling back in should not flash a loading state).

@ProviderFor(chapterContents)
final chapterContentsProvider = ChapterContentsFamily._();

/// A chapter's contents, as the app's layout sees its structure. Read per
/// row as the contents scroll, so no chapter is parsed before its row is
/// shown. Kept alive like [chapterProvider] (the text is kept anyway, and
/// rows scrolling back in should not flash a loading state).

final class ChapterContentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChapterContents>,
          ChapterContents,
          FutureOr<ChapterContents>
        >
    with $FutureModifier<ChapterContents>, $FutureProvider<ChapterContents> {
  /// A chapter's contents, as the app's layout sees its structure. Read per
  /// row as the contents scroll, so no chapter is parsed before its row is
  /// shown. Kept alive like [chapterProvider] (the text is kept anyway, and
  /// rows scrolling back in should not flash a loading state).
  ChapterContentsProvider._({
    required ChapterContentsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chapterContentsProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterContentsHash();

  @override
  String toString() {
    return r'chapterContentsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ChapterContents> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ChapterContents> create(Ref ref) {
    final argument = this.argument as String;
    return chapterContents(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterContentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterContentsHash() => r'0148692adb983e875c9588901e0e51b42333aa51';

/// A chapter's contents, as the app's layout sees its structure. Read per
/// row as the contents scroll, so no chapter is parsed before its row is
/// shown. Kept alive like [chapterProvider] (the text is kept anyway, and
/// rows scrolling back in should not flash a loading state).

final class ChapterContentsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ChapterContents>, String> {
  ChapterContentsFamily._()
    : super(
        retry: null,
        name: r'chapterContentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// A chapter's contents, as the app's layout sees its structure. Read per
  /// row as the contents scroll, so no chapter is parsed before its row is
  /// shown. Kept alive like [chapterProvider] (the text is kept anyway, and
  /// rows scrolling back in should not flash a loading state).

  ChapterContentsProvider call(String key) =>
      ChapterContentsProvider._(argument: key, from: this);

  @override
  String toString() => r'chapterContentsProvider';
}

/// A chapter's lines in reading order: id → display text (for the opening
/// words and the place last read).

@ProviderFor(chapterLines)
final chapterLinesProvider = ChapterLinesFamily._();

/// A chapter's lines in reading order: id → display text (for the opening
/// words and the place last read).

final class ChapterLinesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, String>>,
          Map<String, String>,
          FutureOr<Map<String, String>>
        >
    with
        $FutureModifier<Map<String, String>>,
        $FutureProvider<Map<String, String>> {
  /// A chapter's lines in reading order: id → display text (for the opening
  /// words and the place last read).
  ChapterLinesProvider._({
    required ChapterLinesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chapterLinesProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterLinesHash();

  @override
  String toString() {
    return r'chapterLinesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, String>> create(Ref ref) {
    final argument = this.argument as String;
    return chapterLines(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterLinesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterLinesHash() => r'254971e223a9fd7eece9176afea143589614ffda';

/// A chapter's lines in reading order: id → display text (for the opening
/// words and the place last read).

final class ChapterLinesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Map<String, String>>, String> {
  ChapterLinesFamily._()
    : super(
        retry: null,
        name: r'chapterLinesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// A chapter's lines in reading order: id → display text (for the opening
  /// words and the place last read).

  ChapterLinesProvider call(String key) =>
      ChapterLinesProvider._(argument: key, from: this);

  @override
  String toString() => r'chapterLinesProvider';
}

/// The classes aligned to a chapter, or null when none is.

@ProviderFor(chapterClasses)
final chapterClassesProvider = ChapterClassesFamily._();

/// The classes aligned to a chapter, or null when none is.

final class ChapterClassesProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChapterClasses?>,
          ChapterClasses?,
          FutureOr<ChapterClasses?>
        >
    with $FutureModifier<ChapterClasses?>, $FutureProvider<ChapterClasses?> {
  /// The classes aligned to a chapter, or null when none is.
  ChapterClassesProvider._({
    required ChapterClassesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chapterClassesProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterClassesHash();

  @override
  String toString() {
    return r'chapterClassesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ChapterClasses?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ChapterClasses?> create(Ref ref) {
    final argument = this.argument as String;
    return chapterClasses(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterClassesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterClassesHash() => r'09d0f5197c0640cfb0008aca8c107b4dcba45097';

/// The classes aligned to a chapter, or null when none is.

final class ChapterClassesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ChapterClasses?>, String> {
  ChapterClassesFamily._()
    : super(
        retry: null,
        name: r'chapterClassesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The classes aligned to a chapter, or null when none is.

  ChapterClassesProvider call(String key) =>
      ChapterClassesProvider._(argument: key, from: this);

  @override
  String toString() => r'chapterClassesProvider';
}
