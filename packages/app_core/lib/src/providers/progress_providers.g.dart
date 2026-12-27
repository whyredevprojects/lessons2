// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The single Hive watch on the completions box. Every other completion-
/// derived provider in this file is computed from this one so the UI never
/// opens more than one box.watch() subscription regardless of how many
/// progress widgets are mounted.

@ProviderFor(completionsList)
final completionsListProvider = CompletionsListProvider._();

/// The single Hive watch on the completions box. Every other completion-
/// derived provider in this file is computed from this one so the UI never
/// opens more than one box.watch() subscription regardless of how many
/// progress widgets are mounted.

final class CompletionsListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CompletionItem>>,
          List<CompletionItem>,
          Stream<List<CompletionItem>>
        >
    with
        $FutureModifier<List<CompletionItem>>,
        $StreamProvider<List<CompletionItem>> {
  /// The single Hive watch on the completions box. Every other completion-
  /// derived provider in this file is computed from this one so the UI never
  /// opens more than one box.watch() subscription regardless of how many
  /// progress widgets are mounted.
  CompletionsListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'completionsListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$completionsListHash();

  @$internal
  @override
  $StreamProviderElement<List<CompletionItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CompletionItem>> create(Ref ref) {
    return completionsList(ref);
  }
}

String _$completionsListHash() => r'80efc70d68e89c769cf99c6f374f80431c41c1e5';

@ProviderFor(completedLectureIds)
final completedLectureIdsProvider = CompletedLectureIdsProvider._();

final class CompletedLectureIdsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          FutureOr<Set<String>>
        >
    with $FutureModifier<Set<String>>, $FutureProvider<Set<String>> {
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
  $FutureProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Set<String>> create(Ref ref) {
    return completedLectureIds(ref);
  }
}

String _$completedLectureIdsHash() =>
    r'dea7d30c04e6320140971e1fd217661e7e0d8112';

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
    r'b7d9c6c2c57f641128e47ec3d83b422e7af3a131';

@ProviderFor(progressIndex)
final progressIndexProvider = ProgressIndexProvider._();

final class ProgressIndexProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProgressIndex>,
          ProgressIndex,
          FutureOr<ProgressIndex>
        >
    with $FutureModifier<ProgressIndex>, $FutureProvider<ProgressIndex> {
  ProgressIndexProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'progressIndexProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$progressIndexHash();

  @$internal
  @override
  $FutureProviderElement<ProgressIndex> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProgressIndex> create(Ref ref) {
    return progressIndex(ref);
  }
}

String _$progressIndexHash() => r'2f47d4758dcd109100d7db2e3a77bed061a08b94';

/// Set of module tag IDs that the user has at least one completion in.

@ProviderFor(startedModuleIds)
final startedModuleIdsProvider = StartedModuleIdsProvider._();

/// Set of module tag IDs that the user has at least one completion in.

final class StartedModuleIdsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          FutureOr<Set<String>>
        >
    with $FutureModifier<Set<String>>, $FutureProvider<Set<String>> {
  /// Set of module tag IDs that the user has at least one completion in.
  StartedModuleIdsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'startedModuleIdsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$startedModuleIdsHash();

  @$internal
  @override
  $FutureProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Set<String>> create(Ref ref) {
    return startedModuleIds(ref);
  }
}

String _$startedModuleIdsHash() => r'08c973c64db0b7176f56525f6bd947fd25163865';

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
    r'b6c726b0166d847b85b229cfe18d48ebbcd3767f';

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

String _$tagProgressHash() => r'32c73ea59f078c08dff870db747f2ac18c5730b5';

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

String _$progressSummaryHash() => r'a40fa5c23b81f7b1afa5a83790f6f9e8e3ffb552';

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

@ProviderFor(nextUpLectureForTag)
final nextUpLectureForTagProvider = NextUpLectureForTagFamily._();

final class NextUpLectureForTagProvider
    extends
        $FunctionalProvider<AsyncValue<Lecture?>, Lecture?, FutureOr<Lecture?>>
    with $FutureModifier<Lecture?>, $FutureProvider<Lecture?> {
  NextUpLectureForTagProvider._({
    required NextUpLectureForTagFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'nextUpLectureForTagProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$nextUpLectureForTagHash();

  @override
  String toString() {
    return r'nextUpLectureForTagProvider'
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
    return nextUpLectureForTag(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is NextUpLectureForTagProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$nextUpLectureForTagHash() =>
    r'd7935c8713d1d8b579c8c8df3266c43f5dd769ee';

final class NextUpLectureForTagFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Lecture?>, String> {
  NextUpLectureForTagFamily._()
    : super(
        retry: null,
        name: r'nextUpLectureForTagProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  NextUpLectureForTagProvider call(String tagId) =>
      NextUpLectureForTagProvider._(argument: tagId, from: this);

  @override
  String toString() => r'nextUpLectureForTagProvider';
}
