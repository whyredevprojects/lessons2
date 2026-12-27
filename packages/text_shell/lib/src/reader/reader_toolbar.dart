import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import '../providers/text_providers.dart' show SeriesWording;
import 'reading_options.dart';

/// The reader's toolbar: the teacher whose classes play from the text, the
/// chosen class, Follow along, and the reading options ("Aa": text size and
/// the app's look). The pickers and Follow
/// along are shown only when [series] is not empty (the chapter has aligned
/// classes).
class ReaderToolbar extends StatelessWidget {
  const ReaderToolbar({
    super.key,
    this.series = const [],
    this.teacher,
    this.seriesName,
    this.onTeacher,
    this.classes = const [],
    this.selectedClass,
    this.selectedDownloaded = false,
    this.onOpenClasses,
    this.followAlong = false,
    this.onFollowAlong,
    required this.readingOptions,
  });

  final List<ChapterSeries> series;
  final ChapterSeries? teacher;

  /// What a series is to the listener ([SeriesWording.name]); null for a
  /// teacher.
  final String? seriesName;
  final ValueChanged<ChapterSeries>? onTeacher;

  /// The classes offered by the class picker (the teacher's on this
  /// chapter), the chosen one (null: any class), whether it is downloaded,
  /// and what opens the class list.
  final List<ChapterAlignmentsLecture> classes;
  final ChapterAlignmentsLecture? selectedClass;
  final bool selectedDownloaded;
  final VoidCallback? onOpenClasses;
  final bool followAlong;
  final ValueChanged<bool>? onFollowAlong;

  /// Builds the reading options the "Aa" button opens.
  final WidgetBuilder readingOptions;

  @override
  Widget build(BuildContext context) {
    final aligned = series.isNotEmpty;
    final pickers = [
      Expanded(
        child: TeacherPicker(
          series: series,
          teacher: teacher,
          name: seriesName,
          onSelected: onTeacher,
        ),
      ),
      Expanded(
        child: ClassPicker(
          classes: classes,
          selected: selectedClass,
          downloaded: selectedDownloaded,
          onOpen: onOpenClasses,
        ),
      ),
    ];
    final controls = [
      if (aligned) ...[
        FilterChip(
          key: const ValueKey('reader-follow-along'),
          // Never faded: the chip's default fade cut the last letter on
          // the web when its measured width rounded a hair short.
          label: Text(
            context.l10n.follow,
            softWrap: false,
            overflow: TextOverflow.visible,
          ),
          tooltip: context.l10n.followDetail,
          avatar: Icon(
            followAlong ? Icons.my_location : Icons.location_searching,
            size: 18,
          ),
          showCheckmark: false,
          selected: followAlong,
          onSelected: onFollowAlong,
          visualDensity: VisualDensity.compact,
        ),
        const SizedBox(width: 4),
      ],
      ReadingOptionsButton(optionsBuilder: readingOptions),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: LayoutBuilder(
        builder: (context, box) {
          if (!aligned) {
            return Row(children: [const Spacer(), ...controls]);
          }
          // Teacher and class pickers share a row with the controls when
          // there is room; on a phone they get a row of their own.
          if (box.maxWidth >= 600) {
            return Row(
              children: [...pickers, const SizedBox(width: 8), ...controls],
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: pickers),
              Row(children: [const Spacer(), ...controls]),
            ],
          );
        },
      ),
    );
  }
}

/// A compact class selector: the class whose lines play (null: any class,
/// the teacher's first for each line). Lines it doesn't read play another
/// class of its teacher when one does. A tap opens the class list ([onOpen]), where
/// choosing a class switches the player to it. Marked when the chosen class
/// is [downloaded].
class ClassPicker extends StatelessWidget {
  const ClassPicker({
    super.key,
    required this.classes,
    this.selected,
    this.downloaded = false,
    this.onOpen,
  });

  final List<ChapterAlignmentsLecture> classes;
  final ChapterAlignmentsLecture? selected;
  final bool downloaded;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.headphones_outlined,
          size: 18,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            selected?.title ?? context.l10n.anyClass,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge,
          ),
        ),
        if (downloaded && selected != null) ...[
          const SizedBox(width: 4),
          Icon(
            Icons.offline_pin,
            size: 14,
            color: theme.colorScheme.primary,
            semanticLabel: context.l10n.downloaded,
          ),
        ],
        if (classes.isNotEmpty) const Icon(Icons.arrow_drop_down, size: 20),
      ],
    );
    if (classes.isEmpty || onOpen == null) {
      return Tooltip(
        message: context.l10n.classWord,
        child: Padding(padding: const EdgeInsets.all(8), child: label),
      );
    }
    return Tooltip(
      message: context.l10n.classPlaysAll,
      child: InkWell(
        key: const ValueKey('reader-class'),
        borderRadius: BorderRadius.circular(8),
        onTap: onOpen,
        child: Padding(padding: const EdgeInsets.all(8), child: label),
      ),
    );
  }
}

/// A compact teacher (series) selector.
class TeacherPicker extends StatelessWidget {
  const TeacherPicker({
    super.key,
    required this.series,
    this.teacher,
    this.name,
    this.onSelected,
  });

  final List<ChapterSeries> series;
  final ChapterSeries? teacher;

  /// What a series is to the listener ([SeriesWording.name]); null for a
  /// teacher.
  final String? name;
  final ValueChanged<ChapterSeries>? onSelected;

  @override
  Widget build(BuildContext context) {
    final name = this.name ?? context.l10n.teacher;
    final theme = Theme.of(context);
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.record_voice_over_outlined,
          size: 18,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            teacher?.title ?? name,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge,
          ),
        ),
        if (series.length > 1) const Icon(Icons.arrow_drop_down, size: 20),
      ],
    );
    if (series.length < 2 || onSelected == null) {
      return Tooltip(
        message: name,
        child: Padding(padding: const EdgeInsets.all(8), child: label),
      );
    }
    return PopupMenuButton<ChapterSeries>(
      key: const ValueKey('reader-teacher'),
      tooltip: name,
      initialValue: teacher,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final s in series)
          CheckedPopupMenuItem(
            value: s,
            checked: s == teacher,
            child: Text(s.title),
          ),
      ],
      child: Padding(padding: const EdgeInsets.all(8), child: label),
    );
  }
}
