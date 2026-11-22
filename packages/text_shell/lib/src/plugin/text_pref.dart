import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/text_providers.dart';

/// One preference an extension (a layout or a reader plugin) owns, stored
/// as a plain value under [key] in the text shell's settings store, beside
/// the core settings.
///
/// Declare it once, as a top-level final, and read it with [provider]:
///
/// ```dart
/// final studyGuideView = TextPref<bool>('studyGuide.view', false);
/// ref.watch(studyGuideView.provider);
/// ref.read(studyGuideView.provider.notifier).set(true);
/// ```
///
/// [T] is one of `bool`, `int`, `double`, `String` or `List<String>`.
/// The [key] is `<extension id>.<name>` and is persisted on users' devices:
/// never change an existing key (read a renamed one as a fallback in the
/// owner's own code instead).
final class TextPref<T extends Object> {
  TextPref(this.key, this.defaultValue);

  final String key;

  /// The value while nothing (or something unreadable) is stored.
  final T defaultValue;

  /// [raw], as stored, as a [T]: a number is read as a double for a double
  /// preference; anything else of the wrong type reads as [defaultValue].
  T decode(Object? raw) {
    if (raw is T) return raw;
    final d = defaultValue;
    if (d is double && raw is num) return raw.toDouble() as T;
    if (d is List<String> && raw is List && raw.every((e) => e is String)) {
      return List<String>.unmodifiable(raw.cast<String>()) as T;
    }
    return defaultValue;
  }

  /// The preference's value, kept alive; set it through its notifier.
  late final NotifierProvider<TextPrefNotifier<T>, T> provider =
      NotifierProvider<TextPrefNotifier<T>, T>(
        () => TextPrefNotifier<T>(this),
        name: 'TextPref($key)',
      );

  @override
  String toString() => 'TextPref($key)';
}

/// Holds a [TextPref]'s value: read from the settings store once, written
/// back on [set].
class TextPrefNotifier<T extends Object> extends Notifier<T> {
  TextPrefNotifier(this.pref);

  final TextPref<T> pref;

  @override
  T build() =>
      pref.decode(ref.watch(textSettingsStoreProvider).readValue(pref.key));

  Future<void> set(T value) async {
    state = value;
    await ref.read(textSettingsStoreProvider).writeValue(pref.key, value);
  }
}
