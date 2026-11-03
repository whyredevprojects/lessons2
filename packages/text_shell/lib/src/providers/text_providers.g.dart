// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'text_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The book. Must be overridden by the app (throws otherwise).

@ProviderFor(textSource)
final textSourceProvider = TextSourceProvider._();

/// The book. Must be overridden by the app (throws otherwise).

final class TextSourceProvider
    extends $FunctionalProvider<TextSource, TextSource, TextSource>
    with $Provider<TextSource> {
  /// The book. Must be overridden by the app (throws otherwise).
  TextSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$textSourceHash();

  @$internal
  @override
  $ProviderElement<TextSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TextSource create(Ref ref) {
    return textSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TextSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TextSource>(value),
    );
  }
}

String _$textSourceHash() => r'e41b037bcddfad4d083473a35f3d2f00a44d7f30';

/// Where [TextSettings] persist. Defaults to memory; the app overrides it
/// with [HiveTextSettingsStore].

@ProviderFor(textSettingsStore)
final textSettingsStoreProvider = TextSettingsStoreProvider._();

/// Where [TextSettings] persist. Defaults to memory; the app overrides it
/// with [HiveTextSettingsStore].

final class TextSettingsStoreProvider
    extends
        $FunctionalProvider<
          TextSettingsStore,
          TextSettingsStore,
          TextSettingsStore
        >
    with $Provider<TextSettingsStore> {
  /// Where [TextSettings] persist. Defaults to memory; the app overrides it
  /// with [HiveTextSettingsStore].
  TextSettingsStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textSettingsStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$textSettingsStoreHash();

  @$internal
  @override
  $ProviderElement<TextSettingsStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TextSettingsStore create(Ref ref) {
    return textSettingsStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TextSettingsStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TextSettingsStore>(value),
    );
  }
}

String _$textSettingsStoreHash() => r'8eb7eef655a59683f0cc779e92c9336f412c1a6b';

/// The book's title, shown in the app bar.

@ProviderFor(textShellTitle)
final textShellTitleProvider = TextShellTitleProvider._();

/// The book's title, shown in the app bar.

final class TextShellTitleProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// The book's title, shown in the app bar.
  TextShellTitleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textShellTitleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$textShellTitleHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return textShellTitle(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$textShellTitleHash() => r'59bd2f662112c90d2cbda9a0e71109a2f6419e5a';

@ProviderFor(TextSettingsNotifier)
final textSettingsProvider = TextSettingsNotifierProvider._();

final class TextSettingsNotifierProvider
    extends $NotifierProvider<TextSettingsNotifier, TextSettings> {
  TextSettingsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$textSettingsNotifierHash();

  @$internal
  @override
  TextSettingsNotifier create() => TextSettingsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TextSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TextSettings>(value),
    );
  }
}

String _$textSettingsNotifierHash() =>
    r'e8e9054004abe1c8bf36c86d64dacc89990d0f7f';

abstract class _$TextSettingsNotifier extends $Notifier<TextSettings> {
  TextSettings build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<TextSettings, TextSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TextSettings, TextSettings>,
              TextSettings,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Chapter keys in reading order.

@ProviderFor(chapterKeys)
final chapterKeysProvider = ChapterKeysProvider._();

/// Chapter keys in reading order.

final class ChapterKeysProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  /// Chapter keys in reading order.
  ChapterKeysProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chapterKeysProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chapterKeysHash();

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    return chapterKeys(ref);
  }
}

String _$chapterKeysHash() => r'27a3302f7fae4143e434a4eeea59a5b88421d148';

@ProviderFor(chapter)
final chapterProvider = ChapterFamily._();

final class ChapterProvider
    extends $FunctionalProvider<AsyncValue<Chapter>, Chapter, FutureOr<Chapter>>
    with $FutureModifier<Chapter>, $FutureProvider<Chapter> {
  ChapterProvider._({
    required ChapterFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chapterProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterHash();

  @override
  String toString() {
    return r'chapterProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Chapter> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Chapter> create(Ref ref) {
    final argument = this.argument as String;
    return chapter(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterHash() => r'6f618d5080f4d25350c6a8fa297c67135b2c7c7d';

final class ChapterFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Chapter>, String> {
  ChapterFamily._()
    : super(
        retry: null,
        name: r'chapterProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  ChapterProvider call(String key) =>
      ChapterProvider._(argument: key, from: this);

  @override
  String toString() => r'chapterProvider';
}

/// Which classes read which lines of a chapter; null when none is aligned.

@ProviderFor(chapterAlignments)
final chapterAlignmentsProvider = ChapterAlignmentsFamily._();

/// Which classes read which lines of a chapter; null when none is aligned.

final class ChapterAlignmentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChapterAlignments?>,
          ChapterAlignments?,
          FutureOr<ChapterAlignments?>
        >
    with
        $FutureModifier<ChapterAlignments?>,
        $FutureProvider<ChapterAlignments?> {
  /// Which classes read which lines of a chapter; null when none is aligned.
  ChapterAlignmentsProvider._({
    required ChapterAlignmentsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chapterAlignmentsProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterAlignmentsHash();

  @override
  String toString() {
    return r'chapterAlignmentsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ChapterAlignments?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ChapterAlignments?> create(Ref ref) {
    final argument = this.argument as String;
    return chapterAlignments(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterAlignmentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterAlignmentsHash() => r'db65eb7698ff1e5874cb1c95e7b2382b0084f60e';

/// Which classes read which lines of a chapter; null when none is aligned.

final class ChapterAlignmentsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ChapterAlignments?>, String> {
  ChapterAlignmentsFamily._()
    : super(
        retry: null,
        name: r'chapterAlignmentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Which classes read which lines of a chapter; null when none is aligned.

  ChapterAlignmentsProvider call(String key) =>
      ChapterAlignmentsProvider._(argument: key, from: this);

  @override
  String toString() => r'chapterAlignmentsProvider';
}

@ProviderFor(transcript)
final transcriptProvider = TranscriptFamily._();

final class TranscriptProvider
    extends
        $FunctionalProvider<
          AsyncValue<Transcript?>,
          Transcript?,
          FutureOr<Transcript?>
        >
    with $FutureModifier<Transcript?>, $FutureProvider<Transcript?> {
  TranscriptProvider._({
    required TranscriptFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'transcriptProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$transcriptHash();

  @override
  String toString() {
    return r'transcriptProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Transcript?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Transcript?> create(Ref ref) {
    final argument = this.argument as String;
    return transcript(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TranscriptProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$transcriptHash() => r'1334244c1a0bc06cdfb103b5fe4618d6200fdf46';

final class TranscriptFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Transcript?>, String> {
  TranscriptFamily._()
    : super(
        retry: null,
        name: r'transcriptProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TranscriptProvider call(String lectureId) =>
      TranscriptProvider._(argument: lectureId, from: this);

  @override
  String toString() => r'transcriptProvider';
}

@ProviderFor(outline)
final outlineProvider = OutlineFamily._();

final class OutlineProvider
    extends
        $FunctionalProvider<AsyncValue<Outline?>, Outline?, FutureOr<Outline?>>
    with $FutureModifier<Outline?>, $FutureProvider<Outline?> {
  OutlineProvider._({
    required OutlineFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'outlineProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$outlineHash();

  @override
  String toString() {
    return r'outlineProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Outline?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Outline?> create(Ref ref) {
    final argument = this.argument as String;
    return outline(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is OutlineProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$outlineHash() => r'bed347592fd17648757b6e15c37063279d990444';

final class OutlineFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Outline?>, String> {
  OutlineFamily._()
    : super(
        retry: null,
        name: r'outlineProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  OutlineProvider call(String lectureId) =>
      OutlineProvider._(argument: lectureId, from: this);

  @override
  String toString() => r'outlineProvider';
}

/// Every aligned class's chapters, in reading order: lecture id → chapter
/// keys. A class that reads across a chapter boundary has two.

@ProviderFor(lectureChapters)
final lectureChaptersProvider = LectureChaptersProvider._();

/// Every aligned class's chapters, in reading order: lecture id → chapter
/// keys. A class that reads across a chapter boundary has two.

final class LectureChaptersProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, List<String>>>,
          Map<String, List<String>>,
          FutureOr<Map<String, List<String>>>
        >
    with
        $FutureModifier<Map<String, List<String>>>,
        $FutureProvider<Map<String, List<String>>> {
  /// Every aligned class's chapters, in reading order: lecture id → chapter
  /// keys. A class that reads across a chapter boundary has two.
  LectureChaptersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lectureChaptersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lectureChaptersHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, List<String>>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, List<String>>> create(Ref ref) {
    return lectureChapters(ref);
  }
}

String _$lectureChaptersHash() => r'15b9171c38b2a5dd90af493adaca554651d9f63b';

/// The chapter the listener is following along in: set when a class is
/// played from the text. Autoplay next stays in it, and the mini player
/// opens it.

@ProviderFor(FollowedChapter)
final followedChapterProvider = FollowedChapterProvider._();

/// The chapter the listener is following along in: set when a class is
/// played from the text. Autoplay next stays in it, and the mini player
/// opens it.
final class FollowedChapterProvider
    extends $NotifierProvider<FollowedChapter, String?> {
  /// The chapter the listener is following along in: set when a class is
  /// played from the text. Autoplay next stays in it, and the mini player
  /// opens it.
  FollowedChapterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'followedChapterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$followedChapterHash();

  @$internal
  @override
  FollowedChapter create() => FollowedChapter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$followedChapterHash() => r'26c45b7ea51f2d9bf792e5a6b4e91f93e073405d';

/// The chapter the listener is following along in: set when a class is
/// played from the text. Autoplay next stays in it, and the mini player
/// opens it.

abstract class _$FollowedChapter extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
