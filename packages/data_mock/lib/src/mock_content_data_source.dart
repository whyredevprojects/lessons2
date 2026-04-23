import 'package:data_models/data_models.dart';

class MockContentDataSource implements ContentDataSource {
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
      parentRefs: [ParentRef(parentId: 'torah', displayOrder: 0)],
    ),
    'exodus': const NavigationTag(
      id: 'exodus',
      title: 'Exodus',
      description: 'From slavery to freedom',
      parentRefs: [ParentRef(parentId: 'torah', displayOrder: 1)],
    ),
    'shabbat': const NavigationTag(
      id: 'shabbat',
      title: 'Shabbat',
      description: 'The weekly day of rest',
      parentRefs: [ParentRef(parentId: 'holidays', displayOrder: 0)],
    ),
    'passover': const NavigationTag(
      id: 'passover',
      title: 'Passover',
      description: 'Festival of freedom',
      parentRefs: [ParentRef(parentId: 'holidays', displayOrder: 1)],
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
      description:
          'A deep dive into the opening chapters of Genesis and what they teach us about the nature of existence.',
      durationSeconds: 2700,
      representations: [
        MediaRepresentation(
          id: 'lec1_audio',
          url:
              'https://media.shaarhayichudresources.com/Walters%20original%201%20compact/89%20-%20Tips%20to%20Understand%20the%20Book.mp3',
          type: 'audio',
        ),
      ],
      resources: [
        Resource(
          id: 'lec1_pdf',
          title: 'Source Sheet — Genesis 1-3',
          url:
              'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
        ),
      ],
      navigationTags: [ParentRef(parentId: 'genesis', displayOrder: 0)],
      metaTagIds: ['speaker_cohen'],
    ),
    'lec2': const Lecture(
      id: 'lec2',
      title: 'The Flood Narrative',
      subtitle: 'Destruction and renewal',
      description:
          'Understanding the story of Noah and the flood as a narrative of divine justice and mercy.',
      durationSeconds: 2280,
      representations: [
        MediaRepresentation(
          id: 'lec2_audio',
          url:
              'https://media.shaarhayichudresources.com/Walters%20original%201%20compact/90%20-%20Davening%20and%20Hisbonenus.mp3',
          type: 'audio',
        ),
      ],
      navigationTags: [ParentRef(parentId: 'genesis', displayOrder: 1)],
      metaTagIds: ['speaker_cohen'],
    ),
    'lec3': const Lecture(
      id: 'lec3',
      title: "Abraham's Journey",
      subtitle: 'The first patriarch',
      description:
          'Tracing the journey of Abraham from Ur to Canaan and the covenant that shaped a people.',
      durationSeconds: 3120,
      representations: [
        MediaRepresentation(
          id: 'lec3_audio',
          url:
              'https://media.shaarhayichudresources.com/Walters%20original%201%20compact/91%20-%20Easy%20Maamor.mp3',
          type: 'audio',
        ),
      ],
      navigationTags: [ParentRef(parentId: 'genesis', displayOrder: 2)],
      metaTagIds: ['speaker_levi'],
    ),
    'lec4': const Lecture(
      id: 'lec4',
      title: 'Commandments 1-3',
      subtitle: 'Between man and God',
      description:
          'The first three commandments and their implications for our relationship with the divine.',
      durationSeconds: 1800,
      representations: [
        MediaRepresentation(
          id: 'lec4_audio',
          url:
              'https://media.shaarhayichudresources.com/Walters%20original%201%20compact/92%20-%20Talmud%20or%20Maaseh.mp3',
          type: 'audio',
        ),
      ],
      navigationTags: [ParentRef(parentId: 'exodus', displayOrder: 0)],
      metaTagIds: ['speaker_cohen'],
    ),
    'lec5': const Lecture(
      id: 'lec5',
      title: 'Commandments 4-7',
      subtitle: 'The bridge between realms',
      description:
          'Exploring the commandments that bridge our duties to God and to fellow humans.',
      durationSeconds: 2100,
      representations: [
        MediaRepresentation(
          id: 'lec5_audio',
          url:
              'https://media.shaarhayichudresources.com/Walters%20original%201%20compact/93%20-%20Dvar%20Malchus%20Sichos.mp3',
          type: 'audio',
        ),
      ],
      navigationTags: [ParentRef(parentId: 'exodus', displayOrder: 1)],
      metaTagIds: ['speaker_cohen'],
    ),
    'lec6': const Lecture(
      id: 'lec6',
      title: 'Commandments 8-10',
      subtitle: 'Between man and man',
      description:
          'The final three commandments focusing on interpersonal ethics and societal harmony.',
      durationSeconds: 1680,
      representations: [
        MediaRepresentation(
          id: 'lec6_audio',
          url:
              'https://media.shaarhayichudresources.com/Walters%20original%201%20compact/94%20-%20Heyuli%20T-Shirt.mp3',
          type: 'audio',
        ),
      ],
      navigationTags: [ParentRef(parentId: 'exodus', displayOrder: 2)],
      metaTagIds: ['speaker_levi', 'topic_ethics'],
    ),
    'lec7': const Lecture(
      id: 'lec7',
      title: 'The Meaning of Shabbat',
      subtitle: 'Rest as a spiritual practice',
      description:
          'Exploring the philosophical and practical dimensions of Shabbat observance.',
      durationSeconds: 2400,
      representations: [
        MediaRepresentation(
          id: 'lec7_audio',
          url:
              'https://media.shaarhayichudresources.com/Walters%20original%201%20compact/95%20-%20Stupid%20Questions.mp3',
          type: 'audio',
        ),
      ],
      navigationTags: [
        ParentRef(parentId: 'shabbat', displayOrder: 0),
        ParentRef(parentId: 'philosophy', displayOrder: 1),
      ],
      metaTagIds: ['speaker_levi', 'topic_prayer'],
    ),
    'lec8': const Lecture(
      id: 'lec8',
      title: 'Shabbat Prayers Explained',
      subtitle: 'Understanding the liturgy',
      description:
          'A guided tour through the Shabbat prayer service and the meaning behind each section.',
      durationSeconds: 1980,
      representations: [
        MediaRepresentation(
          id: 'lec8_audio',
          url:
              'https://media.shaarhayichudresources.com/Walters%20original%201%20compact/96%20-%20Ancient%20Philosophies.mp3',
          type: 'audio',
        ),
      ],
      navigationTags: [ParentRef(parentId: 'shabbat', displayOrder: 1)],
      metaTagIds: ['speaker_cohen', 'topic_prayer'],
    ),
    'lec9': const Lecture(
      id: 'lec9',
      title: 'The Seder Night',
      subtitle: 'Retelling the Exodus',
      description:
          'A comprehensive exploration of the Passover Seder — its structure, symbols, and deeper meanings.',
      durationSeconds: 3300,
      representations: [
        MediaRepresentation(
          id: 'lec9_audio',
          url:
              'https://media.shaarhayichudresources.com/Walters%20original%201%20compact/97%20-%20Why%20bad%20things%20happen.mp3',
          type: 'audio',
        ),
      ],
      navigationTags: [ParentRef(parentId: 'passover', displayOrder: 0)],
      metaTagIds: ['speaker_levi'],
    ),
    'lec10': const Lecture(
      id: 'lec10',
      title: 'Free Will in Jewish Thought',
      subtitle: 'Choice and destiny',
      description:
          'Examining the concept of free will through the lenses of Maimonides, Crescas, and modern thinkers.',
      durationSeconds: 2820,
      representations: [
        MediaRepresentation(
          id: 'lec10_audio',
          url:
              'https://media.shaarhayichudresources.com/Walters%20original%201%20compact/98%20-%20Does%20G-d%20Have%202%20Be%20G-d.mp3',
          type: 'audio',
        ),
      ],
      navigationTags: [ParentRef(parentId: 'philosophy', displayOrder: 0)],
      metaTagIds: ['speaker_cohen', 'topic_ethics'],
    ),
  };

  // --- Series ---
  static const _series = <String, Series>{
    'series1': Series(
      id: 'series1',
      title: 'The Ten Commandments',
      subtitle: 'A three-part exploration',
      description:
          'An in-depth series examining all ten commandments and their relevance today.',
      lectureRefs: ['lec4', 'lec5', 'lec6'],
      navigationTags: [ParentRef(parentId: 'exodus', displayOrder: 3)],
      metaTagIds: ['speaker_cohen', 'topic_ethics'],
    ),
  };

  // --- Child lookup: tagId -> children ---

  List<NavigationChild> _childrenOf(String tagId) {
    final children = <NavigationChild>[];

    // Sub-tags
    for (final tag in _navTags.values) {
      for (final ref in tag.parentRefs) {
        if (ref.parentId == tagId) {
          children.add(NavigationChild.subTag(tag));
        }
      }
    }

    // Lectures
    for (final lec in _lectures.values) {
      for (final ref in lec.navigationTags) {
        if (ref.parentId == tagId) {
          children.add(NavigationChild.lecture(lec));
        }
      }
    }

    // Series
    for (final s in _series.values) {
      for (final ref in s.navigationTags) {
        if (ref.parentId == tagId) {
          children.add(NavigationChild.series(s));
        }
      }
    }

    // Sort by displayOrder
    children.sort((a, b) {
      final aOrder = _displayOrder(a, tagId);
      final bOrder = _displayOrder(b, tagId);
      return aOrder.compareTo(bOrder);
    });

    return children;
  }

  int _displayOrder(NavigationChild child, String parentTagId) {
    return switch (child) {
      SubTagChild(:final tag) =>
        tag.parentRefs
            .firstWhere((r) => r.parentId == parentTagId)
            .displayOrder,
      LectureChild(:final lecture) =>
        lecture.navigationTags
            .firstWhere((r) => r.parentId == parentTagId)
            .displayOrder,
      SeriesChild(:final series) =>
        series.navigationTags
            .firstWhere((r) => r.parentId == parentTagId)
            .displayOrder,
      MetaTagChild() => throw UnsupportedError(
        'MetaTag children are sorted by title, not parent order',
      ),
    };
  }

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
      ],
    );
  }

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) async {
    switch (target) {
      case NavigationTagUserTarget(:final id):
        return _childrenOf(id);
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
          return NavigationCrumb(
            title: tag.title,
            target: NavigationChild.subTag(tag),
          );
        case MetaTagUserTarget(:final id):
          final tag = _metaTags[id];
          if (tag == null) throw ArgumentError('Unknown meta tag: $id');
          return NavigationCrumb(
            title: tag.title,
            target: NavigationChild.metaTag(tag),
          );
        case SeriesUserTarget(:final id):
          final series = _series[id];
          if (series == null) throw ArgumentError('Unknown series: $id');
          return NavigationCrumb(
            title: series.title,
            target: NavigationChild.series(series),
          );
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
    if (lecture == null) throw ArgumentError('Unknown lecture: $lectureId');
    return lecture;
  }

  @override
  Future<Series> getSeries(String seriesId) async {
    final series = _series[seriesId];
    if (series == null) throw ArgumentError('Unknown series: $seriesId');
    return series;
  }

  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) async {
    final series = await getSeries(seriesId);
    return series.lectureRefs.map((id) => _lectures[id]!).toList();
  }
}
