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

String _$textShellTitleHash() => r'14eb7c64da9b3d6e46edde73d928abd2ea2b5768';

/// How a chapter is named, by its key and its index in the book: the reader's
/// heading and links, the book's home. The app overrides it for a book whose
/// chapters don't simply count from 1.

@ProviderFor(chapterName)
final chapterNameProvider = ChapterNameProvider._();

/// How a chapter is named, by its key and its index in the book: the reader's
/// heading and links, the book's home. The app overrides it for a book whose
/// chapters don't simply count from 1.

final class ChapterNameProvider
    extends $FunctionalProvider<ChapterName, ChapterName, ChapterName>
    with $Provider<ChapterName> {
  /// How a chapter is named, by its key and its index in the book: the reader's
  /// heading and links, the book's home. The app overrides it for a book whose
  /// chapters don't simply count from 1.
  ChapterNameProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chapterNameProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chapterNameHash();

  @$internal
  @override
  $ProviderElement<ChapterName> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChapterName create(Ref ref) {
    return chapterName(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChapterName value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChapterName>(value),
    );
  }
}

String _$chapterNameHash() => r'eab1ce97b387a17f3522cbced622ffaed2c55c9d';

/// The chapter's number in the contents, or a letter or two in its place;
/// overridden along with [chapterName].

@ProviderFor(chapterMark)
final chapterMarkProvider = ChapterMarkProvider._();

/// The chapter's number in the contents, or a letter or two in its place;
/// overridden along with [chapterName].

final class ChapterMarkProvider
    extends $FunctionalProvider<ChapterName, ChapterName, ChapterName>
    with $Provider<ChapterName> {
  /// The chapter's number in the contents, or a letter or two in its place;
  /// overridden along with [chapterName].
  ChapterMarkProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chapterMarkProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chapterMarkHash();

  @$internal
  @override
  $ProviderElement<ChapterName> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChapterName create(Ref ref) {
    return chapterMark(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChapterName value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChapterName>(value),
    );
  }
}

String _$chapterMarkHash() => r'62445482193682a316bd4450bca6357ba15ca3b5';

/// What the class picker says of the classes on a chapter that are not on it
/// alone, by class id. None by default; overridden by an app whose data says.

@ProviderFor(classParts)
final classPartsProvider = ClassPartsFamily._();

/// What the class picker says of the classes on a chapter that are not on it
/// alone, by class id. None by default; overridden by an app whose data says.

final class ClassPartsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, ClassPart>>,
          Map<String, ClassPart>,
          FutureOr<Map<String, ClassPart>>
        >
    with
        $FutureModifier<Map<String, ClassPart>>,
        $FutureProvider<Map<String, ClassPart>> {
  /// What the class picker says of the classes on a chapter that are not on it
  /// alone, by class id. None by default; overridden by an app whose data says.
  ClassPartsProvider._({
    required ClassPartsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'classPartsProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$classPartsHash();

  @override
  String toString() {
    return r'classPartsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Map<String, ClassPart>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, ClassPart>> create(Ref ref) {
    final argument = this.argument as String;
    return classParts(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ClassPartsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$classPartsHash() => r'407093f40b77aff4b31a32e29ea0aaa232558af4';

/// What the class picker says of the classes on a chapter that are not on it
/// alone, by class id. None by default; overridden by an app whose data says.

final class ClassPartsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Map<String, ClassPart>>, String> {
  ClassPartsFamily._()
    : super(
        retry: null,
        name: r'classPartsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// What the class picker says of the classes on a chapter that are not on it
  /// alone, by class id. None by default; overridden by an app whose data says.

  ClassPartsProvider call(String key) =>
      ClassPartsProvider._(argument: key, from: this);

  @override
  String toString() => r'classPartsProvider';
}

/// The book a chapter is of, where its name ([chapterName]) doesn't say;
/// null when it does. Overridden by an app of several books.

@ProviderFor(chapterBook)
final chapterBookProvider = ChapterBookProvider._();

/// The book a chapter is of, where its name ([chapterName]) doesn't say;
/// null when it does. Overridden by an app of several books.

final class ChapterBookProvider
    extends
        $FunctionalProvider<
          String? Function(String key),
          String? Function(String key),
          String? Function(String key)
        >
    with $Provider<String? Function(String key)> {
  /// The book a chapter is of, where its name ([chapterName]) doesn't say;
  /// null when it does. Overridden by an app of several books.
  ChapterBookProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chapterBookProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chapterBookHash();

  @$internal
  @override
  $ProviderElement<String? Function(String key)> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  String? Function(String key) create(Ref ref) {
    return chapterBook(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? Function(String key) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String? Function(String key)>(value),
    );
  }
}

String _$chapterBookHash() => r'b782d83c739a860ef22b18b7913085159a0337cc';

/// Whether a class is known to learn a chapter that none is aligned to, so
/// that the contents don't say it has none. Overridden by an app whose
/// catalog knows of such classes.

@ProviderFor(chapterHasUnalignedClass)
final chapterHasUnalignedClassProvider = ChapterHasUnalignedClassProvider._();

/// Whether a class is known to learn a chapter that none is aligned to, so
/// that the contents don't say it has none. Overridden by an app whose
/// catalog knows of such classes.

final class ChapterHasUnalignedClassProvider
    extends
        $FunctionalProvider<
          bool Function(String key),
          bool Function(String key),
          bool Function(String key)
        >
    with $Provider<bool Function(String key)> {
  /// Whether a class is known to learn a chapter that none is aligned to, so
  /// that the contents don't say it has none. Overridden by an app whose
  /// catalog knows of such classes.
  ChapterHasUnalignedClassProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chapterHasUnalignedClassProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chapterHasUnalignedClassHash();

  @$internal
  @override
  $ProviderElement<bool Function(String key)> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  bool Function(String key) create(Ref ref) {
    return chapterHasUnalignedClass(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool Function(String key) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool Function(String key)>(value),
    );
  }
}

String _$chapterHasUnalignedClassHash() =>
    r'ba66feca7768684b548d2fe26f966acf968cf0ae';

/// What the reader calls the choice between a chapter's series of classes;
/// overridden by an app whose series differ in something else (the
/// language, say).

@ProviderFor(seriesWording)
final seriesWordingProvider = SeriesWordingProvider._();

/// What the reader calls the choice between a chapter's series of classes;
/// overridden by an app whose series differ in something else (the
/// language, say).

final class SeriesWordingProvider
    extends $FunctionalProvider<SeriesWording, SeriesWording, SeriesWording>
    with $Provider<SeriesWording> {
  /// What the reader calls the choice between a chapter's series of classes;
  /// overridden by an app whose series differ in something else (the
  /// language, say).
  SeriesWordingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'seriesWordingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$seriesWordingHash();

  @$internal
  @override
  $ProviderElement<SeriesWording> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SeriesWording create(Ref ref) {
    return seriesWording(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SeriesWording value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SeriesWording>(value),
    );
  }
}

String _$seriesWordingHash() => r'6272ea5cdbb6726762a5071806051a15c6b4447c';

/// Whether the reader's series is the chosen class's, over the one picked.
/// Overridden by an app whose catalog leads to a class on a text from many
/// places: there, the class says whose it is. By default the pick stands, and
/// a class of another series is offered beside its own.

@ProviderFor(seriesFollowsClass)
final seriesFollowsClassProvider = SeriesFollowsClassProvider._();

/// Whether the reader's series is the chosen class's, over the one picked.
/// Overridden by an app whose catalog leads to a class on a text from many
/// places: there, the class says whose it is. By default the pick stands, and
/// a class of another series is offered beside its own.

final class SeriesFollowsClassProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the reader's series is the chosen class's, over the one picked.
  /// Overridden by an app whose catalog leads to a class on a text from many
  /// places: there, the class says whose it is. By default the pick stands, and
  /// a class of another series is offered beside its own.
  SeriesFollowsClassProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'seriesFollowsClassProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$seriesFollowsClassHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return seriesFollowsClass(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$seriesFollowsClassHash() =>
    r'76a708a90ffcc6f846a62a5a4f110a958d4caeaf';

/// Names a chapter's series for the picker. By default from the series
/// itself; overridden by an app whose data says more.

@ProviderFor(seriesLabel)
final seriesLabelProvider = SeriesLabelProvider._();

/// Names a chapter's series for the picker. By default from the series
/// itself; overridden by an app whose data says more.

final class SeriesLabelProvider
    extends
        $FunctionalProvider<
          SeriesLabel Function(Shiur shiur),
          SeriesLabel Function(Shiur shiur),
          SeriesLabel Function(Shiur shiur)
        >
    with $Provider<SeriesLabel Function(Shiur shiur)> {
  /// Names a chapter's series for the picker. By default from the series
  /// itself; overridden by an app whose data says more.
  SeriesLabelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'seriesLabelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$seriesLabelHash();

  @$internal
  @override
  $ProviderElement<SeriesLabel Function(Shiur shiur)> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SeriesLabel Function(Shiur shiur) create(Ref ref) {
    return seriesLabel(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SeriesLabel Function(Shiur shiur) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SeriesLabel Function(Shiur shiur)>(
        value,
      ),
    );
  }
}

String _$seriesLabelHash() => r'f4e63e7c16af42414aeee450c7f828818de748b3';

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
    r'a86269645b7914177efa18e40511424d927e6dd1';

abstract class _$TextSettingsNotifier extends $Notifier<TextSettings> {
  TextSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TextSettings, TextSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TextSettings, TextSettings>,
              TextSettings,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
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

/// The chapters [key]'s reader goes back and on to, in order: all of them by
/// default. Overridden by an app of several books, for each to end at its
/// last chapter.

@ProviderFor(siblingChapterKeys)
final siblingChapterKeysProvider = SiblingChapterKeysFamily._();

/// The chapters [key]'s reader goes back and on to, in order: all of them by
/// default. Overridden by an app of several books, for each to end at its
/// last chapter.

final class SiblingChapterKeysProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  /// The chapters [key]'s reader goes back and on to, in order: all of them by
  /// default. Overridden by an app of several books, for each to end at its
  /// last chapter.
  SiblingChapterKeysProvider._({
    required SiblingChapterKeysFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'siblingChapterKeysProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$siblingChapterKeysHash();

  @override
  String toString() {
    return r'siblingChapterKeysProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    final argument = this.argument as String;
    return siblingChapterKeys(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SiblingChapterKeysProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$siblingChapterKeysHash() =>
    r'692c6d9654a3045a5046e95404cca6de4ceb2acf';

/// The chapters [key]'s reader goes back and on to, in order: all of them by
/// default. Overridden by an app of several books, for each to end at its
/// last chapter.

final class SiblingChapterKeysFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<String>>, String> {
  SiblingChapterKeysFamily._()
    : super(
        retry: null,
        name: r'siblingChapterKeysProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The chapters [key]'s reader goes back and on to, in order: all of them by
  /// default. Overridden by an app of several books, for each to end at its
  /// last chapter.

  SiblingChapterKeysProvider call(String key) =>
      SiblingChapterKeysProvider._(argument: key, from: this);

  @override
  String toString() => r'siblingChapterKeysProvider';
}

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

/// Which words of [key]'s lines each class reads when, by class id, each in
/// the order it reads them; the reader marks them and follows them through a
/// line taller than the screen. None by default; overridden by an app whose
/// data says.

@ProviderFor(chapterWords)
final chapterWordsProvider = ChapterWordsFamily._();

/// Which words of [key]'s lines each class reads when, by class id, each in
/// the order it reads them; the reader marks them and follows them through a
/// line taller than the screen. None by default; overridden by an app whose
/// data says.

final class ChapterWordsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, List<LineWords>>>,
          Map<String, List<LineWords>>,
          FutureOr<Map<String, List<LineWords>>>
        >
    with
        $FutureModifier<Map<String, List<LineWords>>>,
        $FutureProvider<Map<String, List<LineWords>>> {
  /// Which words of [key]'s lines each class reads when, by class id, each in
  /// the order it reads them; the reader marks them and follows them through a
  /// line taller than the screen. None by default; overridden by an app whose
  /// data says.
  ChapterWordsProvider._({
    required ChapterWordsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chapterWordsProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterWordsHash();

  @override
  String toString() {
    return r'chapterWordsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Map<String, List<LineWords>>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, List<LineWords>>> create(Ref ref) {
    final argument = this.argument as String;
    return chapterWords(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterWordsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterWordsHash() => r'ea02c93c6dce9e2a5ddd73d20937127fc2eeb21d';

/// Which words of [key]'s lines each class reads when, by class id, each in
/// the order it reads them; the reader marks them and follows them through a
/// line taller than the screen. None by default; overridden by an app whose
/// data says.

final class ChapterWordsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Map<String, List<LineWords>>>,
          String
        > {
  ChapterWordsFamily._()
    : super(
        retry: null,
        name: r'chapterWordsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Which words of [key]'s lines each class reads when, by class id, each in
  /// the order it reads them; the reader marks them and follows them through a
  /// line taller than the screen. None by default; overridden by an app whose
  /// data says.

  ChapterWordsProvider call(String key) =>
      ChapterWordsProvider._(argument: key, from: this);

  @override
  String toString() => r'chapterWordsProvider';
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
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
