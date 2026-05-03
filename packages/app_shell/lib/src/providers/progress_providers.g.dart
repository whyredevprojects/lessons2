// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(completedLectureIds)
final completedLectureIdsProvider = CompletedLectureIdsProvider._();

final class CompletedLectureIdsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          Stream<Set<String>>
        >
    with $FutureModifier<Set<String>>, $StreamProvider<Set<String>> {
  CompletedLectureIdsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'completedLectureIdsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$completedLectureIdsHash();

  @$internal
  @override
  $StreamProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Set<String>> create(Ref ref) {
    return completedLectureIds(ref);
  }
}

String _$completedLectureIdsHash() =>
    r'1be8acc73b16f852d194aca5902bbe6e41f4e587';

@ProviderFor(isLectureCompleted)
final isLectureCompletedProvider = IsLectureCompletedFamily._();

final class IsLectureCompletedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  IsLectureCompletedProvider._({
    required IsLectureCompletedFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'isLectureCompletedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$isLectureCompletedHash();

  @override
  String toString() {
    return r'isLectureCompletedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    final argument = this.argument as String;
    return isLectureCompleted(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is IsLectureCompletedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$isLectureCompletedHash() =>
    r'54e9895fd8aac8c4caa89d6f99905c4210eb61ee';

final class IsLectureCompletedFamily extends $Family
    with $FunctionalFamilyOverride<Stream<bool>, String> {
  IsLectureCompletedFamily._()
    : super(
        retry: null,
        name: r'isLectureCompletedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  IsLectureCompletedProvider call(String lectureId) =>
      IsLectureCompletedProvider._(argument: lectureId, from: this);

  @override
  String toString() => r'isLectureCompletedProvider';
}

@ProviderFor(progressTrackedTags)
final progressTrackedTagsProvider = ProgressTrackedTagsProvider._();

final class ProgressTrackedTagsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<NavigationTag>>,
          List<NavigationTag>,
          FutureOr<List<NavigationTag>>
        >
    with
        $FutureModifier<List<NavigationTag>>,
        $FutureProvider<List<NavigationTag>> {
  ProgressTrackedTagsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'progressTrackedTagsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$progressTrackedTagsHash();

  @$internal
  @override
  $FutureProviderElement<List<NavigationTag>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<NavigationTag>> create(Ref ref) {
    return progressTrackedTags(ref);
  }
}

String _$progressTrackedTagsHash() =>
    r'142f8fe379882c926982ae98976d81715ec3fdd8';

@ProviderFor(lectureIdsUnderTag)
final lectureIdsUnderTagProvider = LectureIdsUnderTagFamily._();

final class LectureIdsUnderTagProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  LectureIdsUnderTagProvider._({
    required LectureIdsUnderTagFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'lectureIdsUnderTagProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$lectureIdsUnderTagHash();

  @override
  String toString() {
    return r'lectureIdsUnderTagProvider'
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
    return lectureIdsUnderTag(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LectureIdsUnderTagProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lectureIdsUnderTagHash() =>
    r'18719ffc7e5a61acccccee4f3daa465b75dd497f';

final class LectureIdsUnderTagFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<String>>, String> {
  LectureIdsUnderTagFamily._()
    : super(
        retry: null,
        name: r'lectureIdsUnderTagProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LectureIdsUnderTagProvider call(String tagId) =>
      LectureIdsUnderTagProvider._(argument: tagId, from: this);

  @override
  String toString() => r'lectureIdsUnderTagProvider';
}

@ProviderFor(tagProgress)
final tagProgressProvider = TagProgressFamily._();

final class TagProgressProvider
    extends
        $FunctionalProvider<
          AsyncValue<TagProgressStats>,
          TagProgressStats,
          FutureOr<TagProgressStats>
        >
    with $FutureModifier<TagProgressStats>, $FutureProvider<TagProgressStats> {
  TagProgressProvider._({
    required TagProgressFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'tagProgressProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$tagProgressHash();

  @override
  String toString() {
    return r'tagProgressProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<TagProgressStats> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TagProgressStats> create(Ref ref) {
    final argument = this.argument as String;
    return tagProgress(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TagProgressProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$tagProgressHash() => r'e58abe3bf9d7c8ffe90b2e78d25862e747c9aaf4';

final class TagProgressFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<TagProgressStats>, String> {
  TagProgressFamily._()
    : super(
        retry: null,
        name: r'tagProgressProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TagProgressProvider call(String tagId) =>
      TagProgressProvider._(argument: tagId, from: this);

  @override
  String toString() => r'tagProgressProvider';
}

@ProviderFor(progressSummary)
final progressSummaryProvider = ProgressSummaryProvider._();

final class ProgressSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProgressSummary>,
          ProgressSummary,
          FutureOr<ProgressSummary>
        >
    with $FutureModifier<ProgressSummary>, $FutureProvider<ProgressSummary> {
  ProgressSummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'progressSummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$progressSummaryHash();

  @$internal
  @override
  $FutureProviderElement<ProgressSummary> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProgressSummary> create(Ref ref) {
    return progressSummary(ref);
  }
}

String _$progressSummaryHash() => r'8d4f2b9bcc9fa7a396ee7fbf72c19e8252ae955c';

@ProviderFor(nextUpForSeries)
final nextUpForSeriesProvider = NextUpForSeriesFamily._();

final class NextUpForSeriesProvider
    extends
        $FunctionalProvider<AsyncValue<Lecture?>, Lecture?, FutureOr<Lecture?>>
    with $FutureModifier<Lecture?>, $FutureProvider<Lecture?> {
  NextUpForSeriesProvider._({
    required NextUpForSeriesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'nextUpForSeriesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$nextUpForSeriesHash();

  @override
  String toString() {
    return r'nextUpForSeriesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Lecture?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Lecture?> create(Ref ref) {
    final argument = this.argument as String;
    return nextUpForSeries(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is NextUpForSeriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$nextUpForSeriesHash() => r'74fb37c79cd7da08adff2eabc42c3f00ff99f612';

final class NextUpForSeriesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Lecture?>, String> {
  NextUpForSeriesFamily._()
    : super(
        retry: null,
        name: r'nextUpForSeriesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  NextUpForSeriesProvider call(String seriesId) =>
      NextUpForSeriesProvider._(argument: seriesId, from: this);

  @override
  String toString() => r'nextUpForSeriesProvider';
}
