import 'package:data_models/data_models.dart';

class MockContentDataSource implements ContentDataSource {
  /// Sample audio is synthetic sine tones bundled by the host app (see
  /// `apps/demo/assets/sample_audio/`), so the mock never points at real
  /// lecture recordings. Hosts that use this data source must ship those
  /// assets for playback to work.
  static const _sampleAudio = 'asset:///assets/sample_audio/';

  // --- Navigation Tags ---
  static final _navTags = <String, NavigationTag>{
    'torah': const NavigationTag(
      id: 'torah',
      title: 'Torah Study',
      description: 'Explore the five books of Moses',
    ),
    'philosophy': const NavigationTag(
      id: 'philosophy',
      title: 'Jewish Philosophy',
      description: 'Deep thinking in the Jewish tradition',
    ),
    'holidays': const NavigationTag(
      id: 'holidays',
      title: 'Holidays & Shabbat',
      description: 'Celebrating the Jewish calendar',
    ),
    'genesis': const NavigationTag(
      id: 'genesis',
      title: 'Genesis',
      description: 'The book of beginnings',
      parentId: 'torah',
      displayOrder: 0,
    ),
    'exodus': const NavigationTag(
      id: 'exodus',
      title: 'Exodus',
      description: 'From slavery to freedom',
      parentId: 'torah',
      displayOrder: 1,
    ),
    'shabbat': const NavigationTag(
      id: 'shabbat',
      title: 'Shabbat',
      description: 'The weekly day of rest',
      parentId: 'holidays',
      displayOrder: 0,
    ),
    'passover': const NavigationTag(
      id: 'passover',
      title: 'Passover',
      description: 'Festival of freedom',
      parentId: 'holidays',
      displayOrder: 1,
    ),
    // Extra items: reachable, but listed behind "More".
    'archive': const NavigationTag(
      id: 'archive',
      title: 'Archive',
      description: 'Older recordings, kept available',
      extra: true,
    ),
    'genesis_drafts': const NavigationTag(
      id: 'genesis_drafts',
      title: 'Genesis: Early Recordings',
      description: 'First takes of the Genesis classes',
      parentId: 'torah',
      displayOrder: 2,
      extra: true,
    ),
  };

  // --- Meta Tags ---
  static const _metaTags = <String, MetaTag>{
    'speaker_cohen': MetaTag(
      id: 'speaker_cohen',
      title: 'Rabbi Cohen',
      category: 'speaker',
    ),
    'speaker_levi': MetaTag(
      id: 'speaker_levi',
      title: 'Rabbi Levi',
      category: 'speaker',
    ),
    'topic_prayer': MetaTag(
      id: 'topic_prayer',
      title: 'Prayer',
      category: 'topic',
    ),
    'topic_ethics': MetaTag(
      id: 'topic_ethics',
      title: 'Ethics',
      category: 'topic',
    ),
  };

  // --- Lectures ---
  static final _lectures = <String, Lecture>{
    'lec1': const Lecture(
      id: 'lec1',
      title: 'In the Beginning',
      subtitle: 'Creation and its meaning',
      description: 'A deep dive into the opening chapters of Genesis and what they teach us about the nature of existence.',
      durationSeconds: 2700,
      representations: [
        MediaRepresentation(
          id: 'lec1_audio',
          url: '${_sampleAudio}sample_tone_a.mp3',
          type: 'audio',
        ),
      ],
      resources: [
        Resource(
          id: 'lec1_pdf',
          title: 'Source Sheet — Genesis 1-3',
          url: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
        ),
      ],
      parentId: 'genesis',
      displayOrder: 0,
      metaTagIds: ['speaker_cohen'],
    ),
    'lec2': const Lecture(
      id: 'lec2',
      title: 'The Flood Narrative',
      subtitle: 'Destruction and renewal',
      description: 'Understanding the story of Noah and the flood as a narrative of divine justice and mercy.',
      durationSeconds: 2280,
      representations: [
        MediaRepresentation(
          id: 'lec2_audio',
          url: '${_sampleAudio}sample_tone_b.mp3',
          type: 'audio',
        ),
      ],
      parentId: 'genesis',
      displayOrder: 1,
      metaTagIds: ['speaker_cohen'],
    ),
    'lec3': const Lecture(
      id: 'lec3',
      title: "Abraham's Journey",
      subtitle: 'The first patriarch',
      description: 'Tracing the journey of Abraham from Ur to Canaan and the covenant that shaped a people.',
      durationSeconds: 3120,
      representations: [
        MediaRepresentation(
          id: 'lec3_audio',
          url: '${_sampleAudio}sample_tone_c.mp3',
          type: 'audio',
        ),
      ],
      parentId: 'genesis',
      displayOrder: 2,
      metaTagIds: ['speaker_levi'],
    ),
    'lec4': const Lecture(
      id: 'lec4',
      title: 'Commandments 1-3',
      subtitle: 'Between man and God',
      description: 'The first three commandments and their implications for our relationship with the divine.',
      durationSeconds: 1800,
      representations: [
        MediaRepresentation(
          id: 'lec4_audio',
          url: '${_sampleAudio}sample_tone_a.mp3',
          type: 'audio',
        ),
      ],
      parentId: 'exodus',
      displayOrder: 0,
      metaTagIds: ['speaker_cohen'],
    ),
    'lec5': const Lecture(
      id: 'lec5',
      title: 'Commandments 4-7',
      subtitle: 'The bridge between realms',
      description: 'Exploring the commandments that bridge our duties to God and to fellow humans.',
      durationSeconds: 2100,
      representations: [
        MediaRepresentation(
          id: 'lec5_audio',
          url: '${_sampleAudio}sample_tone_b.mp3',
          type: 'audio',
        ),
      ],
      parentId: 'exodus',
      displayOrder: 1,
      metaTagIds: ['speaker_cohen'],
    ),
    'lec6': const Lecture(
      id: 'lec6',
      title: 'Commandments 8-10',
      subtitle: 'Between man and man',
      description: 'The final three commandments focusing on interpersonal ethics and societal harmony.',
      durationSeconds: 1680,
      representations: [
        MediaRepresentation(
          id: 'lec6_audio',
          url: '${_sampleAudio}sample_tone_c.mp3',
          type: 'audio',
        ),
      ],
      parentId: 'exodus',
      displayOrder: 2,
      metaTagIds: ['speaker_levi', 'topic_ethics'],
    ),
    'lec7': const Lecture(
      id: 'lec7',
      title: 'The Meaning of Shabbat',
      subtitle: 'Rest as a spiritual practice',
      description: 'Exploring the philosophical and practical dimensions of Shabbat observance.',
      durationSeconds: 2400,
      representations: [
        MediaRepresentation(
          id: 'lec7_audio',
          url: '${_sampleAudio}sample_tone_a.mp3',
          type: 'audio',
        ),
      ],
      parentId: 'shabbat',
      displayOrder: 0,
      metaTagIds: ['speaker_levi', 'topic_prayer'],
    ),
    'lec8': const Lecture(
      id: 'lec8',
      title: 'Shabbat Prayers Explained',
      subtitle: 'Understanding the liturgy',
      description: 'A guided tour through the Shabbat prayer service and the meaning behind each section.',
      durationSeconds: 1980,
      representations: [
        MediaRepresentation(
          id: 'lec8_audio',
          url: '${_sampleAudio}sample_tone_b.mp3',
          type: 'audio',
        ),
      ],
      parentId: 'shabbat',
      displayOrder: 1,
      metaTagIds: ['speaker_cohen', 'topic_prayer'],
    ),
    'lec9': const Lecture(
      id: 'lec9',
      title: 'The Seder Night',
      subtitle: 'Retelling the Exodus',
      description: 'A comprehensive exploration of the Passover Seder — its structure, symbols, and deeper meanings.',
      durationSeconds: 3300,
      representations: [
        MediaRepresentation(
          id: 'lec9_audio',
          url: '${_sampleAudio}sample_tone_c.mp3',
          type: 'audio',
        ),
      ],
      parentId: 'passover',
      displayOrder: 0,
      metaTagIds: ['speaker_levi'],
    ),
    'lec10': const Lecture(
      id: 'lec10',
      title: 'Free Will in Jewish Thought',
      subtitle: 'Choice and destiny',
      description: 'Examining the concept of free will through the lenses of Maimonides, Crescas, and modern thinkers.',
      durationSeconds: 2820,
      representations: [
        MediaRepresentation(
          id: 'lec10_audio',
          url: '${_sampleAudio}sample_tone_a.mp3',
          type: 'audio',
        ),
      ],
      parentId: 'philosophy',
      displayOrder: 0,
      metaTagIds: ['speaker_cohen', 'topic_ethics'],
    ),
    // --- Extra lectures (behind "More") ---
    'lec11': const Lecture(
      id: 'lec11',
      title: 'Commandments: Listener Questions',
      subtitle: 'An unedited Q&A session',
      description:
          'Questions from listeners after the Ten Commandments series.',
      durationSeconds: 1500,
      representations: [
        MediaRepresentation(
          id: 'lec11_audio',
          url: '${_sampleAudio}sample_tone_b.mp3',
          type: 'audio',
        ),
      ],
      parentId: 'series1',
      displayOrder: 3,
      metaTagIds: ['speaker_cohen'],
      extra: true,
    ),
    'lec12': const Lecture(
      id: 'lec12',
      title: 'An Early Talk on Creation',
      subtitle: 'From the archive',
      description: 'A first recording of the creation class.',
      durationSeconds: 2000,
      representations: [
        MediaRepresentation(
          id: 'lec12_audio',
          url: '${_sampleAudio}sample_tone_c.mp3',
          type: 'audio',
        ),
      ],
      parentId: 'archive',
      displayOrder: 0,
    ),
    'lec13': const Lecture(
      id: 'lec13',
      title: 'In the Beginning (first take)',
      subtitle: 'Early recording',
      description: 'The first recording of the opening Genesis class.',
      durationSeconds: 2650,
      representations: [
        MediaRepresentation(
          id: 'lec13_audio',
          url: '${_sampleAudio}sample_tone_a.mp3',
          type: 'audio',
        ),
      ],
      parentId: 'genesis_drafts',
      displayOrder: 0,
    ),
    'lec14': const Lecture(
      id: 'lec14',
      title: 'Free Will: Unedited',
      subtitle: 'The full session',
      description: 'The free will class as recorded, before editing.',
      durationSeconds: 3000,
      representations: [
        MediaRepresentation(
          id: 'lec14_audio',
          url: '${_sampleAudio}sample_tone_b.mp3',
          type: 'audio',
        ),
      ],
      parentId: 'series_philosophy_unedited',
      displayOrder: 0,
    ),
  };

  // --- Series ---
  static const _series = <String, Series>{
    'series1': Series(
      id: 'series1',
      title: 'The Ten Commandments',
      subtitle: 'A three-part exploration',
      description: 'An in-depth series examining all ten commandments and their relevance today.',
      lectureRefs: ['lec4', 'lec5', 'lec6', 'lec11'],
      parentId: 'exodus',
      displayOrder: 3,
      metaTagIds: ['speaker_cohen', 'topic_ethics'],
    ),
    'series_philosophy_unedited': Series(
      id: 'series_philosophy_unedited',
      title: 'Philosophy Sessions (unedited)',
      subtitle: 'As recorded',
      description: 'The philosophy classes before editing.',
      lectureRefs: ['lec14'],
      parentId: 'philosophy',
      displayOrder: 1,
      metaTagIds: ['speaker_cohen'],
      extra: true,
    ),
  };

  // --- Pre-built child index: tagId -> sorted children ---

  static final _childIndex = _buildChildIndex();

  static Map<String, List<NavigationChild>> _buildChildIndex() {
    final index = <String, List<NavigationChild>>{};

    void add(String parentId, NavigationChild child, int order) {
      (index[parentId] ??= []).add(child);
    }

    for (final tag in _navTags.values) {
      if (tag.parentId != null) {
        add(tag.parentId!, NavigationChild.subTag(tag), tag.displayOrder);
      }
    }
    for (final lec in _lectures.values) {
      // A lecture whose parent is a series is listed by the series, not as
      // a child of a navigation tag.
      if (lec.parentId != null && !_series.containsKey(lec.parentId)) {
        add(lec.parentId!, NavigationChild.lecture(lec), lec.displayOrder);
      }
    }
    for (final s in _series.values) {
      if (s.parentId != null) {
        add(s.parentId!, NavigationChild.series(s), s.displayOrder);
      }
    }

    for (final children in index.values) {
      children.sort((a, b) => _orderOf(a).compareTo(_orderOf(b)));
    }
    return index;
  }

  static int _orderOf(NavigationChild child) => switch (child) {
    SubTagChild(:final tag) => tag.displayOrder,
    LectureChild(:final lecture) => lecture.displayOrder,
    SeriesChild(:final series) => series.displayOrder,
    MetaTagChild() => 0,
  };

  List<NavigationChild> _metaTagChildrenOf(String metaTagId) {
    final results = <NavigationChild>[];
    for (final lecture in _lectures.values) {
      if (lecture.metaTagIds.contains(metaTagId)) {
        results.add(NavigationChild.lecture(lecture));
      }
    }
    for (final series in _series.values) {
      if (series.metaTagIds.contains(metaTagId)) {
        results.add(NavigationChild.series(series));
      }
    }
    results.sort((a, b) => _titleOf(a).compareTo(_titleOf(b)));
    return results;
  }

  String _titleOf(NavigationChild child) => switch (child) {
    LectureChild(:final lecture) => lecture.title,
    SeriesChild(:final series) => series.title,
    _ => '',
  };

  // --- ContentDataSource implementation ---

  @override
  Future<HomeData> getHomeData() async {
    return const HomeData(
      heroImageUrl: 'https://picsum.photos/800/400',
      topLevelItems: [
        TopLevelItem(
          id: 'top_torah',
          title: 'Torah Study',
          imageUrl: 'https://picsum.photos/seed/torah/300/200',
          target: TopLevelTarget.navigationTag('torah'),
        ),
        TopLevelItem(
          id: 'top_philosophy',
          title: 'Jewish Philosophy',
          imageUrl: 'https://picsum.photos/seed/philosophy/300/200',
          target: TopLevelTarget.navigationTag('philosophy'),
        ),
        TopLevelItem(
          id: 'top_holidays',
          title: 'Holidays & Shabbat',
          imageUrl: 'https://picsum.photos/seed/holidays/300/200',
          target: TopLevelTarget.navigationTag('holidays'),
        ),
        TopLevelItem(
          id: 'top_genesis',
          title: 'Genesis',
          target: TopLevelTarget.navigationTag('genesis'),
        ),
        TopLevelItem(
          id: 'top_shabbat',
          title: 'Shabbat',
          target: TopLevelTarget.navigationTag('shabbat'),
        ),
        TopLevelItem(
          id: 'top_speaker_cohen',
          title: 'Rabbi Cohen',
          target: TopLevelTarget.metaTag('speaker_cohen'),
        ),
        TopLevelItem(
          id: 'top_archive',
          title: 'Archive',
          target: TopLevelTarget.navigationTag('archive'),
          extra: true,
        ),
      ],
    );
  }

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) async {
    switch (target) {
      case NavigationTagUserTarget(:final id):
        return _childIndex[id] ?? [];
      case MetaTagUserTarget(:final id):
        return _metaTagChildrenOf(id);
      default:
        throw ArgumentError(
          'getChildren only accepts navigationTag or metaTag targets',
        );
    }
  }

  @override
  Future<List<NavigationCrumb>> resolveTags(List<UserTarget> targets) async {
    return targets.map((target) {
      switch (target) {
        case NavigationTagUserTarget(:final id):
          final tag = _navTags[id];
          if (tag == null) throw ArgumentError('Unknown nav tag: $id');
          return NavigationCrumb(target: NavigationChild.subTag(tag));
        case MetaTagUserTarget(:final id):
          final tag = _metaTags[id];
          if (tag == null) throw ArgumentError('Unknown meta tag: $id');
          return NavigationCrumb(target: NavigationChild.metaTag(tag));
        case SeriesUserTarget(:final id):
          final series = _series[id];
          if (series == null) throw ArgumentError('Unknown series: $id');
          return NavigationCrumb(target: NavigationChild.series(series));
        default:
          throw ArgumentError(
            'resolveTags only accepts navigationTag, metaTag, or series targets',
          );
      }
    }).toList();
  }

  @override
  Future<Lecture> getLecture(String lectureId) async {
    final lecture = _lectures[lectureId];
    if (lecture == null) {
      throw ContentNotFoundException(kind: 'lecture', id: lectureId);
    }
    return lecture;
  }

  @override
  Future<Series> getSeries(String seriesId) async {
    final series = _series[seriesId];
    if (series == null) {
      throw ContentNotFoundException(kind: 'series', id: seriesId);
    }
    return series;
  }

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) async {
    final series = await getSeries(seriesId);
    return series.lectureRefs.map((id) => _lectures[id]!).toList();
  }

  @override
  Future<NavigationTag> getNavigationTag(String id) async {
    final tag = _navTags[id];
    if (tag == null) {
      throw ContentNotFoundException(kind: 'navigationTag', id: id);
    }
    return tag;
  }

  @override
  Future<MetaTag> getMetaTag(String id) async {
    final tag = _metaTags[id];
    if (tag == null) throw ContentNotFoundException(kind: 'metaTag', id: id);
    return tag;
  }
}
