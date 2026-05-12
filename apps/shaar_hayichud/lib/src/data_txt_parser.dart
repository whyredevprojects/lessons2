// ignore_for_file: avoid_print
import 'package:data_models/data_models.dart';

typedef OnLecture =
    void Function(Lecture lecture, List<String> lines, int index);

class ParsedContent {
  const ParsedContent({
    required this.navTags,
    required this.series,
    required this.lectures,
    required this.topLevelItems,
  });

  final Map<String, NavigationTag> navTags;
  final Map<String, Series> series;
  final Map<String, Lecture> lectures;
  final List<TopLevelItem> topLevelItems;
}

class _IDGenerator {
  int _next = 0;
  String next(String prefix) => '$prefix${_next++}';
}

/// Splits "Title Text:42" into ("Title Text", "42").
/// Falls back to [fallback] if no integer ID suffix is present.
(String title, String id) _parseTitleAndId(
  String text,
  String Function() fallback,
) {
  final colonIdx = text.lastIndexOf(':');
  if (colonIdx > 0) {
    final maybeId = text.substring(colonIdx + 1).trim();
    if (int.tryParse(maybeId) != null) {
      return (text.substring(0, colonIdx).trim(), maybeId);
    }
  }
  return (text, fallback());
}

class DataTxtParser {
  DataTxtParser({this.urlBase = 'https://media.shaarhayichudresources.com'});

  final String urlBase;

  ParsedContent parseContent(Iterable<String> fileLines) => parse(fileLines).$1;

  (ParsedContent, List<String>) parse(
    Iterable<String> fileLines, {
    OnLecture? onLecture,
  }) {
    final lines = fileLines.toList();
    final ids = _IDGenerator();

    final navTags = <String, NavigationTag>{};
    final seriesMap = <String, Series>{};
    final lectures = <String, Lecture>{};
    final topLevelItems = <TopLevelItem>[];

    // Current parser state
    NavigationTag? topTag; // current # section
    NavigationTag? subTag; // current ## section
    Series? currentSeries; // current ### section (null when terminated)
    String currentUrlBase = '';

    // Track per-parent display-order counters
    final displayOrders = <String, int>{};

    int nextOrder(String parentId) {
      final order = displayOrders[parentId] ?? 0;
      displayOrders[parentId] = order + 1;
      return order;
    }

    String? pendingTitle; // title set by the most recent `-` line

    void flushSeries() {
      if (currentSeries != null) {
        seriesMap[currentSeries!.id] = currentSeries!;
        currentSeries = null;
      }
    }

    void addLecture(String filename, double duration, int rawIndex) {
      final title = pendingTitle ?? 'Part ${(lectures.length + 1)}';
      pendingTitle = null;

      final url =
          '$urlBase/${Uri.encodeComponent(currentUrlBase)}/${Uri.encodeComponent(filename)}';

      // Use filename as ID. This allows us to move things around. IDs of sections etc could change, but those are less
      // likely to be favorited etc.
      final id = filename;

      late Lecture lecture;

      if (currentSeries != null) {
        // Inside a ### block: belongs to the series
        lecture = Lecture(
          id: id,
          title: title,
          durationSeconds: duration,
          representations: [
            MediaRepresentation(id: '${id}_audio', url: url, type: 'audio'),
          ],
          parentId: currentSeries!.id,
        );
        lectures[id] = lecture;
        currentSeries = Series(
          id: currentSeries!.id,
          title: currentSeries!.title,
          lectureRefs: [...currentSeries!.lectureRefs, id],
          parentId: currentSeries!.parentId,
          displayOrder: currentSeries!.displayOrder,
        );
      } else {
        // Loose lecture — tag it to the current sub/top tag
        final parentId = subTag?.id ?? topTag?.id;
        if (parentId == null) return; // orphan, skip
        final order = nextOrder(parentId);
        lecture = Lecture(
          id: id,
          title: title,
          durationSeconds: duration,
          representations: [
            MediaRepresentation(id: '${id}_audio', url: url, type: 'audio'),
          ],
          parentId: parentId,
          displayOrder: order,
        );
        lectures[id] = lecture;
      }

      onLecture?.call(lecture, lines, rawIndex);
    }

    for (final (index, rawLine) in lines.indexed) {
      final line = rawLine.trim();

      if (line.isEmpty || line.startsWith('//')) continue;

      // --- # Top-level section ---
      if (line.startsWith('# ')) {
        flushSeries();
        subTag = null;
        pendingTitle = null;

        final (title, id) = _parseTitleAndId(
          line.substring(2).trim(),
          () => ids.next('nav'),
        );
        final tag = NavigationTag(id: id, title: title);
        navTags[id] = tag;
        topTag = tag;

        topLevelItems.add(
          TopLevelItem(
            id: 'top_$id',
            title: title,
            target: TopLevelTarget.navigationTag(id),
          ),
        );
        continue;
      }

      // --- ## Sub-section (or ## alone = terminator) ---
      if (line.startsWith('## ')) {
        flushSeries();
        pendingTitle = null;

        final raw = line.substring(3).trim();
        if (raw.isEmpty) {
          subTag = null;
          continue;
        }
        if (topTag == null) continue;

        final (title, id) = _parseTitleAndId(raw, () => ids.next('nav'));
        final order = nextOrder(topTag.id);
        final tag = NavigationTag(
          id: id,
          title: title,
          parentId: topTag.id,
          displayOrder: order,
        );
        navTags[id] = tag;
        subTag = tag;
        continue;
      }

      // Bare ## terminator
      if (line == '##') {
        flushSeries();
        subTag = null;
        pendingTitle = null;
        continue;
      }

      // --- ### Section (or ### alone = terminator) ---
      if (line.startsWith('### ')) {
        flushSeries();
        pendingTitle = null;

        final raw = line.substring(4).trim();
        if (raw.isEmpty) {
          continue;
        }

        final parentTag = subTag ?? topTag;
        if (parentTag == null) continue;

        final (title, seriesId) = _parseTitleAndId(
          raw,
          () => ids.next('series'),
        );
        final order = nextOrder(parentTag.id);
        currentSeries = Series(
          id: seriesId,
          title: title,
          lectureRefs: const [],
          parentId: parentTag.id,
          displayOrder: order,
        );
        continue;
      }

      // Bare ### terminator
      if (line == '###') {
        flushSeries();
        pendingTitle = null;
        continue;
      }

      // --- > URL base path ---
      if (line.startsWith('> ')) {
        currentUrlBase = line.substring(2).trim();
        continue;
      }

      // --- - Pending title ---
      if (line.startsWith('- ')) {
        pendingTitle = line.substring(2).trim();
        continue;
      }

      // --- mp3/m4a line (with optional :duration suffix) ---
      {
        final colonIdx = line.lastIndexOf(':');
        String filename = line;
        double duration = 0;
        if (colonIdx > 0) {
          final base = line.substring(0, colonIdx);
          final tail = line.substring(colonIdx + 1);
          final parsed = double.tryParse(tail);
          if (parsed != null &&
              (base.endsWith('.mp3') || base.endsWith('.m4a'))) {
            filename = base;
            duration = parsed;
          }
        }
        if (filename.endsWith('.mp3') || filename.endsWith('.m4a')) {
          addLecture(filename, duration, index);
          continue;
        }
      }
    }

    // Flush any trailing open series
    flushSeries();

    return (
      ParsedContent(
        navTags: navTags,
        series: seriesMap,
        lectures: lectures,
        topLevelItems: topLevelItems,
      ),
      lines,
    );
  }
}
