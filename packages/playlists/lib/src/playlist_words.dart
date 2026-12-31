import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import 'playlist.dart';

/// "English and Hebrew".
String languagesNamed(AppLocalizations words, List<String> codes) {
  final names = [for (final c in codes) words.languageName(c)];
  return names.isEmpty ? '' : names.reduce((a, b) => words.twoLanguages(a, b));
}

/// "8 parts · 30 min".
String playlistSize(AppLocalizations words, Playlist p) => joinIsolated([
  words.playlistParts(p.parts.length),
  formatLength(words, p.seconds),
]);

/// What to say of a refusal; null for being signed out, which has a button.
String? refusalSaid(BuildContext context, PlaylistRefusal why) {
  final words = context.l10n;
  if (why.back(DateTime.now()) case final back?) {
    final dates = MaterialLocalizations.of(context);
    final at = back.toLocal();
    final hour = dates.formatTimeOfDay(
      TimeOfDay.fromDateTime(at),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final when = '${dates.formatMediumDate(at)}, $hour';
    return why.isTheirs
        ? words.playlistYoursUsedUp(when)
        : words.playlistBudgetUsedUp(when);
  }
  return switch (why) {
    PlaylistRefusal.signIn => null,
    PlaylistRefusal.short || PlaylistRefusal.topic => words.playlistRefused,
    PlaylistRefusal.help => words.playlistHelp,
    _ => words.playlistFailed,
  };
}

class PlaylistNote extends StatelessWidget {
  const PlaylistNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}
