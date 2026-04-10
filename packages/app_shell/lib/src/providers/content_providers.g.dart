// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$lectureHash() => r'ed84094469fd42fe3480084b3c3342100e836f5a';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [lecture].
@ProviderFor(lecture)
const lectureProvider = LectureFamily();

/// See also [lecture].
class LectureFamily extends Family<AsyncValue<Lecture>> {
  /// See also [lecture].
  const LectureFamily();

  /// See also [lecture].
  LectureProvider call(String lectureId) {
    return LectureProvider(lectureId);
  }

  @override
  LectureProvider getProviderOverride(covariant LectureProvider provider) {
    return call(provider.lectureId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'lectureProvider';
}

/// See also [lecture].
class LectureProvider extends AutoDisposeFutureProvider<Lecture> {
  /// See also [lecture].
  LectureProvider(String lectureId)
    : this._internal(
        (ref) => lecture(ref as LectureRef, lectureId),
        from: lectureProvider,
        name: r'lectureProvider',
        debugGetCreateSourceHash:
            const bool.fromEnvironment('dart.vm.product')
                ? null
                : _$lectureHash,
        dependencies: LectureFamily._dependencies,
        allTransitiveDependencies: LectureFamily._allTransitiveDependencies,
        lectureId: lectureId,
      );

  LectureProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.lectureId,
  }) : super.internal();

  final String lectureId;

  @override
  Override overrideWith(
    FutureOr<Lecture> Function(LectureRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: LectureProvider._internal(
        (ref) => create(ref as LectureRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        lectureId: lectureId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<Lecture> createElement() {
    return _LectureProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LectureProvider && other.lectureId == lectureId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, lectureId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin LectureRef on AutoDisposeFutureProviderRef<Lecture> {
  /// The parameter `lectureId` of this provider.
  String get lectureId;
}

class _LectureProviderElement extends AutoDisposeFutureProviderElement<Lecture>
    with LectureRef {
  _LectureProviderElement(super.provider);

  @override
  String get lectureId => (origin as LectureProvider).lectureId;
}

String _$seriesHash() => r'81ab7a04d368725dd767a2270183bdec4493876a';

/// See also [series].
@ProviderFor(series)
const seriesProvider = SeriesFamily();

/// See also [series].
class SeriesFamily extends Family<AsyncValue<Series>> {
  /// See also [series].
  const SeriesFamily();

  /// See also [series].
  SeriesProvider call(String seriesId) {
    return SeriesProvider(seriesId);
  }

  @override
  SeriesProvider getProviderOverride(covariant SeriesProvider provider) {
    return call(provider.seriesId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'seriesProvider';
}

/// See also [series].
class SeriesProvider extends AutoDisposeFutureProvider<Series> {
  /// See also [series].
  SeriesProvider(String seriesId)
    : this._internal(
        (ref) => series(ref as SeriesRef, seriesId),
        from: seriesProvider,
        name: r'seriesProvider',
        debugGetCreateSourceHash:
            const bool.fromEnvironment('dart.vm.product') ? null : _$seriesHash,
        dependencies: SeriesFamily._dependencies,
        allTransitiveDependencies: SeriesFamily._allTransitiveDependencies,
        seriesId: seriesId,
      );

  SeriesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.seriesId,
  }) : super.internal();

  final String seriesId;

  @override
  Override overrideWith(FutureOr<Series> Function(SeriesRef provider) create) {
    return ProviderOverride(
      origin: this,
      override: SeriesProvider._internal(
        (ref) => create(ref as SeriesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        seriesId: seriesId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<Series> createElement() {
    return _SeriesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SeriesProvider && other.seriesId == seriesId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, seriesId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin SeriesRef on AutoDisposeFutureProviderRef<Series> {
  /// The parameter `seriesId` of this provider.
  String get seriesId;
}

class _SeriesProviderElement extends AutoDisposeFutureProviderElement<Series>
    with SeriesRef {
  _SeriesProviderElement(super.provider);

  @override
  String get seriesId => (origin as SeriesProvider).seriesId;
}

String _$seriesLecturesHash() => r'a739b0f2b4ec405dea3cfa2367969ef8af3ec225';

/// See also [seriesLectures].
@ProviderFor(seriesLectures)
const seriesLecturesProvider = SeriesLecturesFamily();

/// See also [seriesLectures].
class SeriesLecturesFamily extends Family<AsyncValue<List<Lecture>>> {
  /// See also [seriesLectures].
  const SeriesLecturesFamily();

  /// See also [seriesLectures].
  SeriesLecturesProvider call(String seriesId) {
    return SeriesLecturesProvider(seriesId);
  }

  @override
  SeriesLecturesProvider getProviderOverride(
    covariant SeriesLecturesProvider provider,
  ) {
    return call(provider.seriesId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'seriesLecturesProvider';
}

/// See also [seriesLectures].
class SeriesLecturesProvider extends AutoDisposeFutureProvider<List<Lecture>> {
  /// See also [seriesLectures].
  SeriesLecturesProvider(String seriesId)
    : this._internal(
        (ref) => seriesLectures(ref as SeriesLecturesRef, seriesId),
        from: seriesLecturesProvider,
        name: r'seriesLecturesProvider',
        debugGetCreateSourceHash:
            const bool.fromEnvironment('dart.vm.product')
                ? null
                : _$seriesLecturesHash,
        dependencies: SeriesLecturesFamily._dependencies,
        allTransitiveDependencies:
            SeriesLecturesFamily._allTransitiveDependencies,
        seriesId: seriesId,
      );

  SeriesLecturesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.seriesId,
  }) : super.internal();

  final String seriesId;

  @override
  Override overrideWith(
    FutureOr<List<Lecture>> Function(SeriesLecturesRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: SeriesLecturesProvider._internal(
        (ref) => create(ref as SeriesLecturesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        seriesId: seriesId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<Lecture>> createElement() {
    return _SeriesLecturesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SeriesLecturesProvider && other.seriesId == seriesId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, seriesId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin SeriesLecturesRef on AutoDisposeFutureProviderRef<List<Lecture>> {
  /// The parameter `seriesId` of this provider.
  String get seriesId;
}

class _SeriesLecturesProviderElement
    extends AutoDisposeFutureProviderElement<List<Lecture>>
    with SeriesLecturesRef {
  _SeriesLecturesProviderElement(super.provider);

  @override
  String get seriesId => (origin as SeriesLecturesProvider).seriesId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
