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

/// Whether any chapter of the book has section labels: decides whether the
/// reading options offer to hide them (book-wide, so the option doesn't come
/// and go between chapters). Stops at the first labelled chapter.
///
/// A book with no labels loads every chapter to find that out (with a
/// published source, each also refreshes from the network, and an
/// unreachable chapter waits out its fetch timeout). Cheap for Shaar
/// HaYichud, whose first chapter has labels; a book without any should get
/// the flag declared up front instead (see "Section structure is optional"
/// in this package's CLAUDE.md).

@ProviderFor(bookHasLabels)
final bookHasLabelsProvider = BookHasLabelsProvider._();

/// Whether any chapter of the book has section labels: decides whether the
/// reading options offer to hide them (book-wide, so the option doesn't come
/// and go between chapters). Stops at the first labelled chapter.
///
/// A book with no labels loads every chapter to find that out (with a
/// published source, each also refreshes from the network, and an
/// unreachable chapter waits out its fetch timeout). Cheap for Shaar
/// HaYichud, whose first chapter has labels; a book without any should get
/// the flag declared up front instead (see "Section structure is optional"
/// in this package's CLAUDE.md).

final class BookHasLabelsProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether any chapter of the book has section labels: decides whether the
  /// reading options offer to hide them (book-wide, so the option doesn't come
  /// and go between chapters). Stops at the first labelled chapter.
  ///
  /// A book with no labels loads every chapter to find that out (with a
  /// published source, each also refreshes from the network, and an
  /// unreachable chapter waits out its fetch timeout). Cheap for Shaar
  /// HaYichud, whose first chapter has labels; a book without any should get
  /// the flag declared up front instead (see "Section structure is optional"
  /// in this package's CLAUDE.md).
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

/// The span the reader follows on chapter [key]: [readerCurrentSpan] with
/// follow along on, else null.

@ProviderFor(readerFollowedSpan)
final readerFollowedSpanProvider = ReaderFollowedSpanFamily._();

/// The span the reader follows on chapter [key]: [readerCurrentSpan] with
/// follow along on, else null.

final class ReaderFollowedSpanProvider
    extends $FunctionalProvider<Span?, Span?, Span?>
    with $Provider<Span?> {
  /// The span the reader follows on chapter [key]: [readerCurrentSpan] with
  /// follow along on, else null.
  ReaderFollowedSpanProvider._({
    required ReaderFollowedSpanFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'readerFollowedSpanProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$readerFollowedSpanHash();

  @override
  String toString() {
    return r'readerFollowedSpanProvider'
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
    return readerFollowedSpan(ref, argument);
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
    return other is ReaderFollowedSpanProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerFollowedSpanHash() =>
    r'bcccb1641c9a309c0b2891c3280c1db6b20a53ea';

/// The span the reader follows on chapter [key]: [readerCurrentSpan] with
/// follow along on, else null.

final class ReaderFollowedSpanFamily extends $Family
    with $FunctionalFamilyOverride<Span?, String> {
  ReaderFollowedSpanFamily._()
    : super(
        retry: null,
        name: r'readerFollowedSpanProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The span the reader follows on chapter [key]: [readerCurrentSpan] with
  /// follow along on, else null.

  ReaderFollowedSpanProvider call(String key) =>
      ReaderFollowedSpanProvider._(argument: key, from: this);

  @override
  String toString() => r'readerFollowedSpanProvider';
}

/// The class chosen on chapter [key] ([chosenClassIn]): the one in the
/// player when it reads this chapter (an index into its lectures), else
/// null. It plays every line it reads; other lines play another class of
/// its teacher when one reads them.

@ProviderFor(readerSelectedClass)
final readerSelectedClassProvider = ReaderSelectedClassFamily._();

/// The class chosen on chapter [key] ([chosenClassIn]): the one in the
/// player when it reads this chapter (an index into its lectures), else
/// null. It plays every line it reads; other lines play another class of
/// its teacher when one reads them.

final class ReaderSelectedClassProvider
    extends $FunctionalProvider<int?, int?, int?>
    with $Provider<int?> {
  /// The class chosen on chapter [key] ([chosenClassIn]): the one in the
  /// player when it reads this chapter (an index into its lectures), else
  /// null. It plays every line it reads; other lines play another class of
  /// its teacher when one reads them.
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
    r'e40a302ad852ff5403e3130941f35090aab2ac97';

/// The class chosen on chapter [key] ([chosenClassIn]): the one in the
/// player when it reads this chapter (an index into its lectures), else
/// null. It plays every line it reads; other lines play another class of
/// its teacher when one reads them.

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

  /// The class chosen on chapter [key] ([chosenClassIn]): the one in the
  /// player when it reads this chapter (an index into its lectures), else
  /// null. It plays every line it reads; other lines play another class of
  /// its teacher when one reads them.

  ReaderSelectedClassProvider call(String key) =>
      ReaderSelectedClassProvider._(argument: key, from: this);

  @override
  String toString() => r'readerSelectedClassProvider';
}

/// The teacher picked on chapter [key]: the saved one when it has classes
/// here, else the default teacher, else the first; null when no class is
/// aligned to the chapter.

@ProviderFor(readerTeacher)
final readerTeacherProvider = ReaderTeacherFamily._();

/// The teacher picked on chapter [key]: the saved one when it has classes
/// here, else the default teacher, else the first; null when no class is
/// aligned to the chapter.

final class ReaderTeacherProvider
    extends $FunctionalProvider<ChapterSeries?, ChapterSeries?, ChapterSeries?>
    with $Provider<ChapterSeries?> {
  /// The teacher picked on chapter [key]: the saved one when it has classes
  /// here, else the default teacher, else the first; null when no class is
  /// aligned to the chapter.
  ReaderTeacherProvider._({
    required ReaderTeacherFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'readerTeacherProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$readerTeacherHash();

  @override
  String toString() {
    return r'readerTeacherProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<ChapterSeries?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChapterSeries? create(Ref ref) {
    final argument = this.argument as String;
    return readerTeacher(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChapterSeries? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChapterSeries?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderTeacherProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerTeacherHash() => r'09e8d36c704a7146b62a451660e38bc8ff3510ae';

/// The teacher picked on chapter [key]: the saved one when it has classes
/// here, else the default teacher, else the first; null when no class is
/// aligned to the chapter.

final class ReaderTeacherFamily extends $Family
    with $FunctionalFamilyOverride<ChapterSeries?, String> {
  ReaderTeacherFamily._()
    : super(
        retry: null,
        name: r'readerTeacherProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The teacher picked on chapter [key]: the saved one when it has classes
  /// here, else the default teacher, else the first; null when no class is
  /// aligned to the chapter.

  ReaderTeacherProvider call(String key) =>
      ReaderTeacherProvider._(argument: key, from: this);

  @override
  String toString() => r'readerTeacherProvider';
}

/// Lines of chapter [key] whose play button plays another teacher than the
/// reader's ([teacherInEffect]: the chosen class's teacher, else the one
/// picked), so it is marked. Whether the chosen class itself reads a line
/// plays no part.

@ProviderFor(readerMarkedLines)
final readerMarkedLinesProvider = ReaderMarkedLinesFamily._();

/// Lines of chapter [key] whose play button plays another teacher than the
/// reader's ([teacherInEffect]: the chosen class's teacher, else the one
/// picked), so it is marked. Whether the chosen class itself reads a line
/// plays no part.

final class ReaderMarkedLinesProvider
    extends $FunctionalProvider<Set<String>, Set<String>, Set<String>>
    with $Provider<Set<String>> {
  /// Lines of chapter [key] whose play button plays another teacher than the
  /// reader's ([teacherInEffect]: the chosen class's teacher, else the one
  /// picked), so it is marked. Whether the chosen class itself reads a line
  /// plays no part.
  ReaderMarkedLinesProvider._({
    required ReaderMarkedLinesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'readerMarkedLinesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$readerMarkedLinesHash();

  @override
  String toString() {
    return r'readerMarkedLinesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Set<String>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Set<String> create(Ref ref) {
    final argument = this.argument as String;
    return readerMarkedLines(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderMarkedLinesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerMarkedLinesHash() => r'e3d8b11ebe6e0833aaf06c88306b3b9a48a98b5a';

/// Lines of chapter [key] whose play button plays another teacher than the
/// reader's ([teacherInEffect]: the chosen class's teacher, else the one
/// picked), so it is marked. Whether the chosen class itself reads a line
/// plays no part.

final class ReaderMarkedLinesFamily extends $Family
    with $FunctionalFamilyOverride<Set<String>, String> {
  ReaderMarkedLinesFamily._()
    : super(
        retry: null,
        name: r'readerMarkedLinesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Lines of chapter [key] whose play button plays another teacher than the
  /// reader's ([teacherInEffect]: the chosen class's teacher, else the one
  /// picked), so it is marked. Whether the chosen class itself reads a line
  /// plays no part.

  ReaderMarkedLinesProvider call(String key) =>
      ReaderMarkedLinesProvider._(argument: key, from: this);

  @override
  String toString() => r'readerMarkedLinesProvider';
}

/// Where the chosen class on chapter [key] stands in its text: the line at
/// its saved position (where it resumes; [resumePoint], as the player
/// loads it), else its first. Null while that position is still being
/// read, or with no class chosen.
///
/// Goes by the saved position, not the player's: it is known before the
/// class finishes loading, while the player's is unknown until its start is
/// in place. A paused class's saved position is where it stopped; a playing
/// one's trails it by up to the save interval (a few seconds).

@ProviderFor(readerChosenClassLine)
final readerChosenClassLineProvider = ReaderChosenClassLineFamily._();

/// Where the chosen class on chapter [key] stands in its text: the line at
/// its saved position (where it resumes; [resumePoint], as the player
/// loads it), else its first. Null while that position is still being
/// read, or with no class chosen.
///
/// Goes by the saved position, not the player's: it is known before the
/// class finishes loading, while the player's is unknown until its start is
/// in place. A paused class's saved position is where it stopped; a playing
/// one's trails it by up to the save interval (a few seconds).

final class ReaderChosenClassLineProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// Where the chosen class on chapter [key] stands in its text: the line at
  /// its saved position (where it resumes; [resumePoint], as the player
  /// loads it), else its first. Null while that position is still being
  /// read, or with no class chosen.
  ///
  /// Goes by the saved position, not the player's: it is known before the
  /// class finishes loading, while the player's is unknown until its start is
  /// in place. A paused class's saved position is where it stopped; a playing
  /// one's trails it by up to the save interval (a few seconds).
  ReaderChosenClassLineProvider._({
    required ReaderChosenClassLineFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'readerChosenClassLineProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$readerChosenClassLineHash();

  @override
  String toString() {
    return r'readerChosenClassLineProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    final argument = this.argument as String;
    return readerChosenClassLine(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderChosenClassLineProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerChosenClassLineHash() =>
    r'2d497505251c1fe7464230b022cf99955e008322';

/// Where the chosen class on chapter [key] stands in its text: the line at
/// its saved position (where it resumes; [resumePoint], as the player
/// loads it), else its first. Null while that position is still being
/// read, or with no class chosen.
///
/// Goes by the saved position, not the player's: it is known before the
/// class finishes loading, while the player's is unknown until its start is
/// in place. A paused class's saved position is where it stopped; a playing
/// one's trails it by up to the save interval (a few seconds).

final class ReaderChosenClassLineFamily extends $Family
    with $FunctionalFamilyOverride<String?, String> {
  ReaderChosenClassLineFamily._()
    : super(
        retry: null,
        name: r'readerChosenClassLineProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Where the chosen class on chapter [key] stands in its text: the line at
  /// its saved position (where it resumes; [resumePoint], as the player
  /// loads it), else its first. Null while that position is still being
  /// read, or with no class chosen.
  ///
  /// Goes by the saved position, not the player's: it is known before the
  /// class finishes loading, while the player's is unknown until its start is
  /// in place. A paused class's saved position is where it stopped; a playing
  /// one's trails it by up to the save interval (a few seconds).

  ReaderChosenClassLineProvider call(String key) =>
      ReaderChosenClassLineProvider._(argument: key, from: this);

  @override
  String toString() => r'readerChosenClassLineProvider';
}

/// What the reader's class picker shows on chapter [key]: the teacher, the
/// chosen class, the classes offered (the teacher's on this chapter, plus
/// the chosen one when it is another teacher's, played from elsewhere) and
/// how many of those are the teacher's own.

@ProviderFor(readerClassChoice)
final readerClassChoiceProvider = ReaderClassChoiceFamily._();

/// What the reader's class picker shows on chapter [key]: the teacher, the
/// chosen class, the classes offered (the teacher's on this chapter, plus
/// the chosen one when it is another teacher's, played from elsewhere) and
/// how many of those are the teacher's own.

final class ReaderClassChoiceProvider
    extends
        $FunctionalProvider<
          ReaderClassChoice,
          ReaderClassChoice,
          ReaderClassChoice
        >
    with $Provider<ReaderClassChoice> {
  /// What the reader's class picker shows on chapter [key]: the teacher, the
  /// chosen class, the classes offered (the teacher's on this chapter, plus
  /// the chosen one when it is another teacher's, played from elsewhere) and
  /// how many of those are the teacher's own.
  ReaderClassChoiceProvider._({
    required ReaderClassChoiceFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'readerClassChoiceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$readerClassChoiceHash();

  @override
  String toString() {
    return r'readerClassChoiceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<ReaderClassChoice> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReaderClassChoice create(Ref ref) {
    final argument = this.argument as String;
    return readerClassChoice(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReaderClassChoice value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReaderClassChoice>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderClassChoiceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerClassChoiceHash() => r'786054bfef5e7924189937c6c11d6e6de567959e';

/// What the reader's class picker shows on chapter [key]: the teacher, the
/// chosen class, the classes offered (the teacher's on this chapter, plus
/// the chosen one when it is another teacher's, played from elsewhere) and
/// how many of those are the teacher's own.

final class ReaderClassChoiceFamily extends $Family
    with $FunctionalFamilyOverride<ReaderClassChoice, String> {
  ReaderClassChoiceFamily._()
    : super(
        retry: null,
        name: r'readerClassChoiceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the reader's class picker shows on chapter [key]: the teacher, the
  /// chosen class, the classes offered (the teacher's on this chapter, plus
  /// the chosen one when it is another teacher's, played from elsewhere) and
  /// how many of those are the teacher's own.

  ReaderClassChoiceProvider call(String key) =>
      ReaderClassChoiceProvider._(argument: key, from: this);

  @override
  String toString() => r'readerClassChoiceProvider';
}
