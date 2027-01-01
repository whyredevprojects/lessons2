import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show PickAction, Picks, TestKeys;

import '../providers/text_providers.dart';
import 'plugin_providers.dart';

/// Chapters of the text: a part of it, or several picked from its contents.
final class ChapterPick {
  ChapterPick({
    required this.name,
    required this.keys,
    this.partId,
    Set<String>? partIds,
    this.single = const {},
  }) : partIds = partIds ?? {?partId};

  /// What they are of: the part's name, or that of the one whose contents
  /// they were picked from.
  final String name;

  /// In order.
  final List<String> keys;

  /// The part, by an id that stays its own, when they are all of it.
  final String? partId;

  /// The parts all of whose chapters are among [keys]: [partId], or those
  /// picked.
  final Set<String> partIds;

  /// Those of [keys] picked by themselves, and not with a part.
  final Set<String> single;
}

/// The chapters a part has now, by its [ChapterPick.partId]. Here the one
/// part is the whole text; a text with more of them overrides it.
final partChaptersProvider = FutureProvider.family<List<String>, String>(
  (ref, partId) => ref.watch(chapterKeysProvider.future),
);

/// What a part is called; null for the whole of a text that is one part.
final partNameProvider = Provider.family<String?, String>(
  (ref, partId) => null,
);

/// Something a [ReaderPlugin] lets the reader do with chapters from the
/// contents (setting them as a goal, say). The contents show the buttons
/// and do the picking; they know nothing of what any action does.
abstract class ChaptersAction {
  const ChaptersAction();

  IconData get icon;

  /// Its button's words: for all of a part, else ([ofPart] false) for the
  /// chapters picked. [on] is what [isOn] says of it.
  String label(AppLocalizations words, {bool ofPart = false, bool on = false});

  /// Whether it was done with the part [partId] already. Watch what it
  /// depends on with [ref].
  bool isOn(WidgetRef ref, String partId) => false;

  /// True when it was done, false when the reader thought better of it.
  Future<bool> run(BuildContext context, WidgetRef ref, ChapterPick chapters);
}

/// What can be done with the chapters picked from the contents of [name];
/// [keysOf] is the chapters of an id picked there, [partIdOf] the part it is
/// (null for a chapter), and [ids] all of them in order.
List<PickAction> chapterPickActions(
  BuildContext context,
  WidgetRef ref, {
  required String name,
  required List<String> ids,
  required Iterable<String> Function(String id) keysOf,
  String? Function(String id)? partIdOf,
}) => [
  for (final plugin in ref.watch(readerPluginsProvider))
    for (final action in plugin.contentsActions)
      PickAction(
        label: action.label(context.l10n),
        icon: action.icon,
        onPicked: (picked) => action.run(
          context,
          ref,
          ChapterPick(
            name: name,
            keys: [
              for (final id in ids)
                if (picked.contains(id)) ...keysOf(id),
            ],
            partIds: {
              for (final id in ids)
                if (picked.contains(id)) ?partIdOf?.call(id),
            },
            single: {
              for (final id in ids)
                if (picked.contains(id) && partIdOf?.call(id) == null)
                  ...keysOf(id),
            },
          ),
        ),
      ),
];

/// The buttons over the contents of a part of the text ([part], null where
/// there is none to speak of, as over a list of books) and the one that
/// starts picking from them. Nothing when no plugin has an action.
class ContentsActions extends ConsumerWidget {
  const ContentsActions({super.key, this.part, required this.picks});

  final ChapterPick? part;
  final Picks? picks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = [
      for (final plugin in ref.watch(readerPluginsProvider))
        ...plugin.contentsActions,
    ];
    if (actions.isEmpty) return const SizedBox.shrink();
    final part = this.part;
    final picks = this.picks;
    final words = context.l10n;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        if (part != null)
          for (final action in actions)
            if (action.isOn(ref, part.partId!) case final on)
              FilledButton.tonalIcon(
                onPressed: () => action.run(context, ref, part),
                icon: Icon(on ? Icons.check : action.icon, size: 18),
                label: Text(action.label(words, ofPart: true, on: on)),
              ),
        if (picks != null)
          TextButton.icon(
            key: TestKeys.startPicking,
            onPressed: picks.active ? null : picks.start,
            icon: const Icon(Icons.checklist, size: 18),
            label: Text(words.select),
          ),
      ],
    );
  }
}
