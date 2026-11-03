// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A chapter's outline, derived from its text. Read per row as the contents
/// scroll, so no chapter is parsed before its row is shown. Kept alive like
/// [chapterProvider] (the text is kept anyway, and rows scrolling back in
/// should not flash a loading state).

@ProviderFor(chapterOutline)
final chapterOutlineProvider = ChapterOutlineFamily._();

/// A chapter's outline, derived from its text. Read per row as the contents
/// scroll, so no chapter is parsed before its row is shown. Kept alive like
/// [chapterProvider] (the text is kept anyway, and rows scrolling back in
/// should not flash a loading state).

final class ChapterOutlineProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChapterOutline>,
          ChapterOutline,
          FutureOr<ChapterOutline>
        >
    with $FutureModifier<ChapterOutline>, $FutureProvider<ChapterOutline> {
  /// A chapter's outline, derived from its text. Read per row as the contents
  /// scroll, so no chapter is parsed before its row is shown. Kept alive like
  /// [chapterProvider] (the text is kept anyway, and rows scrolling back in
  /// should not flash a loading state).
  ChapterOutlineProvider._({
    required ChapterOutlineFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chapterOutlineProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterOutlineHash();

  @override
  String toString() {
    return r'chapterOutlineProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ChapterOutline> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ChapterOutline> create(Ref ref) {
    final argument = this.argument as String;
    return chapterOutline(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterOutlineProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterOutlineHash() => r'd16243e18c0bdd807f50c716c559da1b8331343b';

/// A chapter's outline, derived from its text. Read per row as the contents
/// scroll, so no chapter is parsed before its row is shown. Kept alive like
/// [chapterProvider] (the text is kept anyway, and rows scrolling back in
/// should not flash a loading state).

final class ChapterOutlineFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ChapterOutline>, String> {
  ChapterOutlineFamily._()
    : super(
        retry: null,
        name: r'chapterOutlineProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// A chapter's outline, derived from its text. Read per row as the contents
  /// scroll, so no chapter is parsed before its row is shown. Kept alive like
  /// [chapterProvider] (the text is kept anyway, and rows scrolling back in
  /// should not flash a loading state).

  ChapterOutlineProvider call(String key) =>
      ChapterOutlineProvider._(argument: key, from: this);

  @override
  String toString() => r'chapterOutlineProvider';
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
