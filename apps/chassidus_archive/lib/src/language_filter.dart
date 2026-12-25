import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:material_ui/material_ui.dart';

/// Which languages the archive shows classes in: any one, two or all three.
/// A class with no language, or one that isn't known, always shows.
///
/// All that knows of the choice is here and in the two that read
/// [languageFilterProvider]: the content source, and the texts' classes (with
/// the study guides made from them).
class LanguageFilter extends Notifier<Set<SpokenLanguage>> {
  @override
  Set<SpokenLanguage> build() {
    final saved = ref.watch(languageFilterStoreProvider).read();
    final languages = {
      for (final l in SpokenLanguage.values)
        if (saved == null || saved.contains(l.code)) l,
    };
    return languages.isEmpty ? SpokenLanguage.values.toSet() : languages;
  }

  /// Turns [language] on or off. The last one stays on.
  void toggle(SpokenLanguage language) {
    final next = {
      for (final l in SpokenLanguage.values)
        if (state.contains(l) != (l == language)) l,
    };
    if (next.isEmpty) return;
    state = next;
    ref.read(languageFilterStoreProvider).write([for (final l in next) l.code]);
  }
}

final languageFilterProvider =
    NotifierProvider<LanguageFilter, Set<SpokenLanguage>>(LanguageFilter.new);

extension Passes on Set<SpokenLanguage> {
  bool passes(Recording r) => r.language == null || contains(r.language);

  /// Whether nothing is left out.
  bool get isAll => length == SpokenLanguage.values.length;
}

/// Where the choice is kept, by the languages' codes; null before one.
abstract interface class LanguageFilterStore {
  List<String>? read();
  Future<void> write(List<String> codes);
}

class MemoryLanguageFilterStore implements LanguageFilterStore {
  MemoryLanguageFilterStore([this._codes]);

  List<String>? _codes;

  @override
  List<String>? read() => _codes;

  @override
  Future<void> write(List<String> codes) async => _codes = codes;
}

/// In a Hive box of its own; Hive must already be initialised.
class HiveLanguageFilterStore implements LanguageFilterStore {
  HiveLanguageFilterStore._(this._box);

  // On users' devices: never rename either.
  static const _boxName = 'archive_languages';
  static const _key = 'shown';

  final Box<List<dynamic>> _box;

  static Future<HiveLanguageFilterStore> open() async =>
      HiveLanguageFilterStore._(await Hive.openBox<List<dynamic>>(_boxName));

  @override
  List<String>? read() => _box.get(_key)?.cast<String>();

  @override
  Future<void> write(List<String> codes) => _box.put(_key, codes);
}

final languageFilterStoreProvider = Provider<LanguageFilterStore>(
  (ref) => MemoryLanguageFilterStore(),
);

extension LanguageName on SpokenLanguage {
  String get label => switch (this) {
    SpokenLanguage.english => 'English',
    SpokenLanguage.hebrew => 'Hebrew',
    SpokenLanguage.yiddish => 'Yiddish',
  };
}

/// The app bar's button for the choice; while some are left out it names
/// those shown.
class LanguageFilterButton extends ConsumerWidget {
  const LanguageFilterButton({super.key, required this.catalog});

  final ArchiveCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ref.watch(languageFilterProvider);
    void open() => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (_) => LanguageFilterSheet(catalog: catalog),
    );
    if (shown.isAll) {
      return IconButton(
        icon: const Icon(Icons.translate),
        tooltip: 'Languages of the classes',
        onPressed: open,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Tooltip(
        message:
            'Classes in ${[for (final l in shown) l.label].join(' and ')} only',
        child: FilledButton.tonalIcon(
          style: FilledButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          icon: const Icon(Icons.translate, size: 18),
          label: Text(
            [for (final l in shown) l.code.toUpperCase()].join(' + '),
          ),
          onPressed: open,
        ),
      ),
    );
  }
}

/// The choice, applied as each is tapped.
class LanguageFilterSheet extends ConsumerWidget {
  const LanguageFilterSheet({super.key, required this.catalog});

  final ArchiveCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final shown = ref.watch(languageFilterProvider);
    int count(SpokenLanguage? language) =>
        catalog.recordings.where((r) => r.language == language).length;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text('Show classes in', style: theme.textTheme.titleMedium),
          ),
          for (final l in SpokenLanguage.values)
            CheckboxListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text(l.label),
              subtitle: Text(classCount(count(l))),
              value: shown.contains(l),
              onChanged: shown.length == 1 && shown.contains(l)
                  ? null
                  : (_) => ref.read(languageFilterProvider.notifier).toggle(l),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Text(
              '${shown.length == 1 ? 'At least one stays on. ' : ''}'
              '${classCount(count(null))} with no language, such as niggunim, '
              'always show.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// `1,234 classes`.
String classCount(int n) {
  final digits = '$n'.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );
  return n == 1 ? '1 class' : '$digits classes';
}
