import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:ui/ui.dart' show clockTime;

import 'reading_options.dart';
import 'shiur.dart';

/// The reader's toolbar: the shiur that plays from the text, the button that
/// starts it or goes on with it, its parts, Follow along, and the reading
/// options ("Aa": text size and the app's look). All but the last are shown
/// only when [series] is not empty (the chapter has aligned classes).
class ReaderToolbar extends StatelessWidget {
  const ReaderToolbar({
    super.key,
    this.series = const [],
    this.shiur,
    this.chooseLabel,
    this.onOpenShiurim,
    this.start,
    this.onStart,
    this.parts = const [],
    this.selectedPart,
    this.selectedDownloaded = false,
    this.onOpenParts,
    this.followAlong = false,
    this.onFollowAlong,
    required this.readingOptions,
  });

  /// The shiurim on the chapter, the one chosen, what choosing one is called
  /// and what opens the list of them.
  final List<ChapterSeries> series;
  final ChapterSeries? shiur;
  final String? chooseLabel;
  final VoidCallback? onOpenShiurim;

  /// Where [onStart] plays the shiur from; null for no button.
  final ShiurStart? start;
  final VoidCallback? onStart;

  /// The recordings of the shiur on this chapter, the one in the player (or
  /// null), whether it is downloaded, and what opens the list of them.
  final List<ChapterAlignmentsLecture> parts;
  final ChapterAlignmentsLecture? selectedPart;
  final bool selectedDownloaded;
  final VoidCallback? onOpenParts;
  final bool followAlong;
  final ValueChanged<bool>? onFollowAlong;

  /// Builds the reading options the "Aa" button opens.
  final WidgetBuilder readingOptions;

  @override
  Widget build(BuildContext context) {
    final aligned = series.isNotEmpty;
    final picker = ShiurPicker(
      series: series,
      shiur: shiur,
      label: chooseLabel,
      onOpen: onOpenShiurim,
    );
    final playing = [
      if (start case final start?) ...[
        Flexible(
          flex: 3,
          child: StartButton(start: start, onPressed: onStart),
        ),
        const SizedBox(width: 4),
      ],
      Flexible(
        flex: 2,
        child: PartPicker(
          parts: parts,
          selected:
              selectedPart ??
              (start != null && start!.resumes ? start!.part : null),
          downloaded: selectedDownloaded,
          onOpen: onOpenParts,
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
          // The shiur shares a row with the rest when there is room; on a
          // phone its name gets a row of its own.
          if (box.maxWidth >= 600) {
            return Row(
              children: [
                Expanded(child: picker),
                Expanded(child: Row(children: playing)),
                const SizedBox(width: 8),
                ...controls,
              ],
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(alignment: AlignmentDirectional.centerStart, child: picker),
              Row(
                children: [
                  Expanded(child: Row(children: playing)),
                  const SizedBox(width: 4),
                  ...controls,
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Starts the shiur on this chapter, or goes on where it was left.
class StartButton extends StatelessWidget {
  const StartButton({super.key, required this.start, this.onPressed});

  final ShiurStart start;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    return Tooltip(
      message: start.resumes
          ? words.continueShiurFrom(clockTime(start.at))
          : words.startShiur,
      child: FilledButton.icon(
        key: const ValueKey('reader-start'),
        style: FilledButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsetsDirectional.only(start: 10, end: 14),
        ),
        onPressed: onPressed,
        icon: const Icon(Icons.play_arrow, size: 20),
        label: Text(
          start.resumes ? words.continueShiur : words.startShiur,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// The parts of the shiur on this chapter: the one in the player ([selected])
/// or how many there are. A tap opens the list ([onOpen]). Marked when the
/// selected one is [downloaded].
class PartPicker extends StatelessWidget {
  const PartPicker({
    super.key,
    required this.parts,
    this.selected,
    this.downloaded = false,
    this.onOpen,
  });

  final List<ChapterAlignmentsLecture> parts;
  final ChapterAlignmentsLecture? selected;
  final bool downloaded;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    if (parts.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final words = context.l10n;
    return Tooltip(
      message: selected?.title ?? words.partsOfShiur,
      child: InkWell(
        key: const ValueKey('reader-class'),
        borderRadius: BorderRadius.circular(8),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  switch (selected) {
                    final part? when parts.length > 1 => partName(
                      words,
                      part,
                      parts,
                    ),
                    _ => words.partsOnChapter(parts.length),
                  },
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
                  semanticLabel: words.downloaded,
                ),
              ],
              if (onOpen != null) const Icon(Icons.arrow_drop_down, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// The shiur chosen, by name; a tap opens the list of them ([onOpen]) where
/// the chapter has more than one.
class ShiurPicker extends StatelessWidget {
  const ShiurPicker({
    super.key,
    required this.series,
    this.shiur,
    this.label,
    this.onOpen,
  });

  final List<ChapterSeries> series;
  final ChapterSeries? shiur;

  /// What is being chosen, when it isn't a shiur.
  final String? label;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final label = this.label ?? context.l10n.chooseShiur;
    final theme = Theme.of(context);
    final choice = series.length > 1 && onOpen != null;
    final name = Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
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
              shiur?.title ?? label,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge,
            ),
          ),
          if (choice) const Icon(Icons.arrow_drop_down, size: 20),
        ],
      ),
    );
    return Tooltip(
      message: label,
      child: choice
          ? InkWell(
              key: const ValueKey('reader-shiur'),
              borderRadius: BorderRadius.circular(8),
              onTap: onOpen,
              child: name,
            )
          : name,
    );
  }
}
