// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reader_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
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

/// The words the class in the player last started to read of the followed
/// line on chapter [key] ([chapterWords]): they stay current until it reads
/// others, as a line does. Null when nothing is followed, before the line's
/// first words, or when the data doesn't say.

@ProviderFor(readerFollowedWords)
final readerFollowedWordsProvider = ReaderFollowedWordsFamily._();

/// The words the class in the player last started to read of the followed
/// line on chapter [key] ([chapterWords]): they stay current until it reads
/// others, as a line does. Null when nothing is followed, before the line's
/// first words, or when the data doesn't say.

final class ReaderFollowedWordsProvider
    extends $FunctionalProvider<LineWords?, LineWords?, LineWords?>
    with $Provider<LineWords?> {
  /// The words the class in the player last started to read of the followed
  /// line on chapter [key] ([chapterWords]): they stay current until it reads
  /// others, as a line does. Null when nothing is followed, before the line's
  /// first words, or when the data doesn't say.
  ReaderFollowedWordsProvider._({
    required ReaderFollowedWordsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'readerFollowedWordsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$readerFollowedWordsHash();

  @override
  String toString() {
    return r'readerFollowedWordsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<LineWords?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LineWords? create(Ref ref) {
    final argument = this.argument as String;
    return readerFollowedWords(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LineWords? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LineWords?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderFollowedWordsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerFollowedWordsHash() =>
    r'aa4a77f99a80c46ef0e04acbf3c860fb8194d600';

/// The words the class in the player last started to read of the followed
/// line on chapter [key] ([chapterWords]): they stay current until it reads
/// others, as a line does. Null when nothing is followed, before the line's
/// first words, or when the data doesn't say.

final class ReaderFollowedWordsFamily extends $Family
    with $FunctionalFamilyOverride<LineWords?, String> {
  ReaderFollowedWordsFamily._()
    : super(
        retry: null,
        name: r'readerFollowedWordsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The words the class in the player last started to read of the followed
  /// line on chapter [key] ([chapterWords]): they stay current until it reads
  /// others, as a line does. Null when nothing is followed, before the line's
  /// first words, or when the data doesn't say.

  ReaderFollowedWordsProvider call(String key) =>
      ReaderFollowedWordsProvider._(argument: key, from: this);

  @override
  String toString() => r'readerFollowedWordsProvider';
}

/// Every reading of words on chapter [key] by the class in the player.

@ProviderFor(readerClassWords)
final readerClassWordsProvider = ReaderClassWordsFamily._();

/// Every reading of words on chapter [key] by the class in the player.

final class ReaderClassWordsProvider
    extends
        $FunctionalProvider<List<LineWords>, List<LineWords>, List<LineWords>>
    with $Provider<List<LineWords>> {
  /// Every reading of words on chapter [key] by the class in the player.
  ReaderClassWordsProvider._({
    required ReaderClassWordsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'readerClassWordsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$readerClassWordsHash();

  @override
  String toString() {
    return r'readerClassWordsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<LineWords>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<LineWords> create(Ref ref) {
    final argument = this.argument as String;
    return readerClassWords(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<LineWords> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<LineWords>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderClassWordsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerClassWordsHash() => r'd6a3969a6a3e9c091efe7cd4eb11cc7562b512e9';

/// Every reading of words on chapter [key] by the class in the player.

final class ReaderClassWordsFamily extends $Family
    with $FunctionalFamilyOverride<List<LineWords>, String> {
  ReaderClassWordsFamily._()
    : super(
        retry: null,
        name: r'readerClassWordsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Every reading of words on chapter [key] by the class in the player.

  ReaderClassWordsProvider call(String key) =>
      ReaderClassWordsProvider._(argument: key, from: this);

  @override
  String toString() => r'readerClassWordsProvider';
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

/// The teacher picked on chapter [key]: the saved series when it has
/// classes here, else another series of its teacher here, else the default
/// teacher, else the first; null when no class is aligned to the chapter.
/// With [seriesFollowsClass], the chosen class's teacher comes before all.

@ProviderFor(readerTeacher)
final readerTeacherProvider = ReaderTeacherFamily._();

/// The teacher picked on chapter [key]: the saved series when it has
/// classes here, else another series of its teacher here, else the default
/// teacher, else the first; null when no class is aligned to the chapter.
/// With [seriesFollowsClass], the chosen class's teacher comes before all.

final class ReaderTeacherProvider
    extends $FunctionalProvider<ChapterSeries?, ChapterSeries?, ChapterSeries?>
    with $Provider<ChapterSeries?> {
  /// The teacher picked on chapter [key]: the saved series when it has
  /// classes here, else another series of its teacher here, else the default
  /// teacher, else the first; null when no class is aligned to the chapter.
  /// With [seriesFollowsClass], the chosen class's teacher comes before all.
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

String _$readerTeacherHash() => r'e89c7aeb4271a1ab70c1c399014ba0ac6a375113';

/// The teacher picked on chapter [key]: the saved series when it has
/// classes here, else another series of its teacher here, else the default
/// teacher, else the first; null when no class is aligned to the chapter.
/// With [seriesFollowsClass], the chosen class's teacher comes before all.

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

  /// The teacher picked on chapter [key]: the saved series when it has
  /// classes here, else another series of its teacher here, else the default
  /// teacher, else the first; null when no class is aligned to the chapter.
  /// With [seriesFollowsClass], the chosen class's teacher comes before all.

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

/// [classStartsOn] for chapter [key]: the reader's teacher's classes that
/// start well before their first line here, by that line's id, so the line
/// offers the class's start.

@ProviderFor(readerClassStarts)
final readerClassStartsProvider = ReaderClassStartsFamily._();

/// [classStartsOn] for chapter [key]: the reader's teacher's classes that
/// start well before their first line here, by that line's id, so the line
/// offers the class's start.

final class ReaderClassStartsProvider
    extends
        $FunctionalProvider<
          Map<String, ClassStart>,
          Map<String, ClassStart>,
          Map<String, ClassStart>
        >
    with $Provider<Map<String, ClassStart>> {
  /// [classStartsOn] for chapter [key]: the reader's teacher's classes that
  /// start well before their first line here, by that line's id, so the line
  /// offers the class's start.
  ReaderClassStartsProvider._({
    required ReaderClassStartsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'readerClassStartsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$readerClassStartsHash();

  @override
  String toString() {
    return r'readerClassStartsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Map<String, ClassStart>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, ClassStart> create(Ref ref) {
    final argument = this.argument as String;
    return readerClassStarts(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, ClassStart> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, ClassStart>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderClassStartsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerClassStartsHash() => r'208fd01460e73ec7a258ab645a3dbd34273357f1';

/// [classStartsOn] for chapter [key]: the reader's teacher's classes that
/// start well before their first line here, by that line's id, so the line
/// offers the class's start.

final class ReaderClassStartsFamily extends $Family
    with $FunctionalFamilyOverride<Map<String, ClassStart>, String> {
  ReaderClassStartsFamily._()
    : super(
        retry: null,
        name: r'readerClassStartsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// [classStartsOn] for chapter [key]: the reader's teacher's classes that
  /// start well before their first line here, by that line's id, so the line
  /// offers the class's start.

  ReaderClassStartsProvider call(String key) =>
      ReaderClassStartsProvider._(argument: key, from: this);

  @override
  String toString() => r'readerClassStartsProvider';
}

/// Where the reader's shiur on chapter [key] is started or gone on with
/// ([shiurStart]): the place of the class in the player when it is one of its
/// parts, paused. Null while one plays (the player pauses it), while the
/// places are being read, and with no shiur.

@ProviderFor(readerShiurStart)
final readerShiurStartProvider = ReaderShiurStartFamily._();

/// Where the reader's shiur on chapter [key] is started or gone on with
/// ([shiurStart]): the place of the class in the player when it is one of its
/// parts, paused. Null while one plays (the player pauses it), while the
/// places are being read, and with no shiur.

final class ReaderShiurStartProvider
    extends $FunctionalProvider<ShiurStart?, ShiurStart?, ShiurStart?>
    with $Provider<ShiurStart?> {
  /// Where the reader's shiur on chapter [key] is started or gone on with
  /// ([shiurStart]): the place of the class in the player when it is one of its
  /// parts, paused. Null while one plays (the player pauses it), while the
  /// places are being read, and with no shiur.
  ReaderShiurStartProvider._({
    required ReaderShiurStartFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'readerShiurStartProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$readerShiurStartHash();

  @override
  String toString() {
    return r'readerShiurStartProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<ShiurStart?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ShiurStart? create(Ref ref) {
    final argument = this.argument as String;
    return readerShiurStart(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShiurStart? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShiurStart?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderShiurStartProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerShiurStartHash() => r'bead57f842a90d21a370b1cc87a394b7e2f0d160';

/// Where the reader's shiur on chapter [key] is started or gone on with
/// ([shiurStart]): the place of the class in the player when it is one of its
/// parts, paused. Null while one plays (the player pauses it), while the
/// places are being read, and with no shiur.

final class ReaderShiurStartFamily extends $Family
    with $FunctionalFamilyOverride<ShiurStart?, String> {
  ReaderShiurStartFamily._()
    : super(
        retry: null,
        name: r'readerShiurStartProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Where the reader's shiur on chapter [key] is started or gone on with
  /// ([shiurStart]): the place of the class in the player when it is one of its
  /// parts, paused. Null while one plays (the player pauses it), while the
  /// places are being read, and with no shiur.

  ReaderShiurStartProvider call(String key) =>
      ReaderShiurStartProvider._(argument: key, from: this);

  @override
  String toString() => r'readerShiurStartProvider';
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
