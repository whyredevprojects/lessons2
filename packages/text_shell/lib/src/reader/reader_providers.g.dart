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

String _$readerTeacherHash() =>
    r'944f713ad0109cec1f75f433e9fdf0e9bb201f0d';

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

String _$readerMarkedLinesHash() =>
    r'39c2dc938c2ccabd26027f39783661252e216741';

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
/// class finishes loading, while the player's still shows the previous
/// class's until the seek lands. A paused class's saved position is where
/// it stopped; a playing one's follows it within a few seconds.

@ProviderFor(readerChosenClassLine)
final readerChosenClassLineProvider = ReaderChosenClassLineFamily._();

/// Where the chosen class on chapter [key] stands in its text: the line at
/// its saved position (where it resumes; [resumePoint], as the player
/// loads it), else its first. Null while that position is still being
/// read, or with no class chosen.
///
/// Goes by the saved position, not the player's: it is known before the
/// class finishes loading, while the player's still shows the previous
/// class's until the seek lands. A paused class's saved position is where
/// it stopped; a playing one's follows it within a few seconds.

final class ReaderChosenClassLineProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// Where the chosen class on chapter [key] stands in its text: the line at
  /// its saved position (where it resumes; [resumePoint], as the player
  /// loads it), else its first. Null while that position is still being
  /// read, or with no class chosen.
  ///
  /// Goes by the saved position, not the player's: it is known before the
  /// class finishes loading, while the player's still shows the previous
  /// class's until the seek lands. A paused class's saved position is where
  /// it stopped; a playing one's follows it within a few seconds.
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
    r'dd996ed5adf97046467b92b347640f77bc5155a6';

/// Where the chosen class on chapter [key] stands in its text: the line at
/// its saved position (where it resumes; [resumePoint], as the player
/// loads it), else its first. Null while that position is still being
/// read, or with no class chosen.
///
/// Goes by the saved position, not the player's: it is known before the
/// class finishes loading, while the player's still shows the previous
/// class's until the seek lands. A paused class's saved position is where
/// it stopped; a playing one's follows it within a few seconds.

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
  /// class finishes loading, while the player's still shows the previous
  /// class's until the seek lands. A paused class's saved position is where
  /// it stopped; a playing one's follows it within a few seconds.

  ReaderChosenClassLineProvider call(String key) =>
      ReaderChosenClassLineProvider._(argument: key, from: this);

  @override
  String toString() => r'readerChosenClassLineProvider';
}
