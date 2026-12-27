import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart';

import '../providers/from_start_offer.dart';

/// [offer]'s label, the site's wording: "From start of class (1:04
/// earlier)", or "From start of this chapter in the class (0:20 earlier)"
/// for a class's part on a later chapter.
String fromStartLabel(AppLocalizations words, StartOffer offer) {
  final time = clockTime(offer.earlier);
  return offer.isClassStart
      ? words.fromStartOfClass(time)
      : words.fromStartOfChapter(time);
}

/// The standing [StartOffer] as a small button attached under the mini
/// player (the site's "⏮ From start of class" button): one short row in the
/// player's colour, covering nothing. Empty while nothing is offered for the
/// class in the player.
class FromStartBar extends ConsumerWidget {
  const FromStartBar({super.key});

  static const buttonKey = ValueKey('fromStart');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offer = ref.watch(fromStartOfferProvider);
    final playing = ref.watch(
      playbackProvider.select((s) => s.currentLecture?.id),
    );
    if (offer == null || offer.lectureId != playing) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: Tooltip(
            message: context.l10n.playFrom(clockTime(offer.start)),
            child: OutlinedButton.icon(
              key: buttonKey,
              onPressed: () => ref.read(fromStartOfferProvider.notifier).take(),
              icon: const Icon(Icons.skip_previous, size: 18),
              label: Text(
                fromStartLabel(context.l10n, offer),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: const Size(0, 32),
                padding: const EdgeInsetsDirectional.fromSTEB(10, 0, 14, 0),
                textStyle: theme.textTheme.labelMedium,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
