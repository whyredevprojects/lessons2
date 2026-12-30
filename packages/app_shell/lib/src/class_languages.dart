import 'package:app_services/app_services.dart' show openWholeBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import 'library_config.dart';

/// The languages an app's classes are given in, which its listeners choose
/// among: any one, or several. It has nothing to do with the interface's
/// language, which is another setting.
///
/// Here is the choice; the app's content source leaves out what is in
/// [hiddenLanguagesProvider].
final class ClassLanguages {
  const ClassLanguages(this.counts, {this.withNone = 0});

  /// How many classes there are in each, by its code, in the order shown.
  final Map<String, int> counts;

  /// How many classes have no language, or an unknown one: they always show.
  final int withNone;
}

/// The languages the listener turned off, by code; empty for all shown.
class HiddenLanguages extends Notifier<Set<String>> {
  Iterable<String> get _all =>
      ref.read(libraryConfigProvider).classLanguages?.counts.keys ?? const [];

  @override
  Set<String> build() {
    ref.watch(libraryConfigProvider);
    final shown = ref.watch(languageFilterStoreProvider).read();
    if (shown == null || !_all.any(shown.contains)) return const {};
    return {..._all.where((l) => !shown.contains(l))};
  }

  /// Turns [language] on or off. The last one stays on.
  void toggle(String language) {
    final hidden = {
      for (final l in _all)
        if (state.contains(l) != (l == language)) l,
    };
    final shown = [..._all.where((l) => !hidden.contains(l))];
    if (shown.isEmpty) return;
    state = hidden;
    ref.read(languageFilterStoreProvider).write(shown);
  }
}

final hiddenLanguagesProvider = NotifierProvider<HiddenLanguages, Set<String>>(
  HiddenLanguages.new,
);

/// Where the choice is kept, as the codes shown; null before one.
abstract interface class LanguageFilterStore {
  List<String>? read();
  Future<void> write(List<String> shown);
}

class MemoryLanguageFilterStore implements LanguageFilterStore {
  MemoryLanguageFilterStore([this._shown]);

  List<String>? _shown;

  @override
  List<String>? read() => _shown;

  @override
  Future<void> write(List<String> shown) async => _shown = shown;
}

/// In a Hive box of its own; Hive must already be initialised.
class HiveLanguageFilterStore implements LanguageFilterStore {
  HiveLanguageFilterStore._(this._box, {required this.lostSome});

  // On users' devices: never rename either.
  static const _boxName = 'archive_languages';
  static const _key = 'shown';

  final Box<List<dynamic>> _box;

  static Future<HiveLanguageFilterStore> open() async {
    final (:box, :lost) = await openWholeBox<List<dynamic>>(_boxName);
    return HiveLanguageFilterStore._(box, lostSome: lost);
  }

  /// Whether the choice may have been lost as it was opened.
  final bool lostSome;

  /// Each change to the choice.
  Stream<void> get edits => _box.watch();

  @override
  List<String>? read() => _box.get(_key)?.cast<String>();

  @override
  Future<void> write(List<String> shown) => _box.put(_key, shown);
}

final languageFilterStoreProvider = Provider<LanguageFilterStore>(
  (ref) => MemoryLanguageFilterStore(),
);

/// The app bar's button for the choice, for `LibraryConfig.appBarActions`;
/// while some are left out it names those shown.
class LanguageFilterButton extends ConsumerWidget {
  const LanguageFilterButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final languages = ref.watch(libraryConfigProvider).classLanguages;
    if (languages == null) return const SizedBox.shrink();
    final hidden = ref.watch(hiddenLanguagesProvider);
    final shown = languages.counts.keys.where((l) => !hidden.contains(l));
    void open() => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                context.l10n.classLanguages,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const LanguageFilterChoices(indent: 24),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
    if (hidden.isEmpty) {
      return IconButton(
        key: TestKeys.languageFilter,
        icon: const Icon(Icons.filter_list),
        tooltip: l10n.classLanguages,
        onPressed: open,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Tooltip(
        message: l10n.classesOnlyIn(
          shown.map(l10n.languageName).join(l10n.pick(en: ' and ', he: ' וב')),
        ),
        child: FilledButton.tonalIcon(
          key: TestKeys.languageFilter,
          style: FilledButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          icon: const Icon(Icons.filter_list, size: 18),
          label: Text(shown.map(l10n.languageName).join(' + ')),
          onPressed: open,
        ),
      ),
    );
  }
}

/// The choice, applied as each is tapped: the button's sheet, and a section
/// of Settings.
class LanguageFilterChoices extends ConsumerWidget {
  const LanguageFilterChoices({super.key, this.indent = 16});

  final double indent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final languages = ref.watch(libraryConfigProvider).classLanguages;
    if (languages == null) return const SizedBox.shrink();
    final hidden = ref.watch(hiddenLanguagesProvider);
    final one = languages.counts.length - hidden.length == 1;
    final notes = [
      if (one) l10n.languageStaysOn,
      if (languages.withNone > 0) l10n.noLanguageShown(languages.withNone),
    ].join(' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(key: code, value: count)
            in languages.counts.entries)
          CheckboxListTile(
            key: TestKeys.classLanguage(code),
            contentPadding: EdgeInsets.symmetric(horizontal: indent),
            title: Text(l10n.languageName(code)),
            subtitle: Text(l10n.classCount(count)),
            value: !hidden.contains(code),
            onChanged: one && !hidden.contains(code)
                ? null
                : (_) =>
                      ref.read(hiddenLanguagesProvider.notifier).toggle(code),
          ),
        if (notes.isNotEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(indent, 8, indent, 8),
            child: Text(
              notes,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
