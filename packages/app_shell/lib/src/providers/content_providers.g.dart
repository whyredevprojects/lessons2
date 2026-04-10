// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(lecture)
final lectureProvider = LectureFamily._();

final class LectureProvider
    extends $FunctionalProvider<AsyncValue<Lecture>, Lecture, FutureOr<Lecture>>
    with $FutureModifier<Lecture>, $FutureProvider<Lecture> {
  LectureProvider._({
    required LectureFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'lectureProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$lectureHash();

  @override
  String toString() {
    return r'lectureProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Lecture> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Lecture> create(Ref ref) {
    final argument = this.argument as String;
    return lecture(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LectureProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lectureHash() => r'ed84094469fd42fe3480084b3c3342100e836f5a';

final class LectureFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Lecture>, String> {
  LectureFamily._()
    : super(
        retry: null,
        name: r'lectureProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LectureProvider call(String lectureId) =>
      LectureProvider._(argument: lectureId, from: this);

  @override
  String toString() => r'lectureProvider';
}

@ProviderFor(series)
final seriesProvider = SeriesFamily._();

final class SeriesProvider
    extends $FunctionalProvider<AsyncValue<Series>, Series, FutureOr<Series>>
    with $FutureModifier<Series>, $FutureProvider<Series> {
  SeriesProvider._({
    required SeriesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'seriesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$seriesHash();

  @override
  String toString() {
    return r'seriesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Series> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Series> create(Ref ref) {
    final argument = this.argument as String;
    return series(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SeriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$seriesHash() => r'81ab7a04d368725dd767a2270183bdec4493876a';

final class SeriesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Series>, String> {
  SeriesFamily._()
    : super(
        retry: null,
        name: r'seriesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SeriesProvider call(String seriesId) =>
      SeriesProvider._(argument: seriesId, from: this);

  @override
  String toString() => r'seriesProvider';
}

@ProviderFor(seriesLectures)
final seriesLecturesProvider = SeriesLecturesFamily._();

final class SeriesLecturesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Lecture>>,
          List<Lecture>,
          FutureOr<List<Lecture>>
        >
    with $FutureModifier<List<Lecture>>, $FutureProvider<List<Lecture>> {
  SeriesLecturesProvider._({
    required SeriesLecturesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'seriesLecturesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$seriesLecturesHash();

  @override
  String toString() {
    return r'seriesLecturesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Lecture>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Lecture>> create(Ref ref) {
    final argument = this.argument as String;
    return seriesLectures(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SeriesLecturesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$seriesLecturesHash() => r'a739b0f2b4ec405dea3cfa2367969ef8af3ec225';

final class SeriesLecturesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Lecture>>, String> {
  SeriesLecturesFamily._()
    : super(
        retry: null,
        name: r'seriesLecturesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SeriesLecturesProvider call(String seriesId) =>
      SeriesLecturesProvider._(argument: seriesId, from: this);

  @override
  String toString() => r'seriesLecturesProvider';
}
