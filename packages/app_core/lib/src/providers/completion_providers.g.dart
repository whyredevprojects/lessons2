// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'completion_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The single Hive watch on the completions box. Whatever else is worked out
/// from completions watches this, so the UI never opens more than one
/// `box.watch()` however many widgets show them.

@ProviderFor(completionsList)
final completionsListProvider = CompletionsListProvider._();

/// The single Hive watch on the completions box. Whatever else is worked out
/// from completions watches this, so the UI never opens more than one
/// `box.watch()` however many widgets show them.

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
  /// The single Hive watch on the completions box. Whatever else is worked out
  /// from completions watches this, so the UI never opens more than one
  /// `box.watch()` however many widgets show them.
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
