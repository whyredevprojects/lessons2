import 'package:l10n/l10n.dart';

/// A class's length (audio duration in [seconds]), rounded to whole
/// minutes. The one length format every screen and shell uses.
String formatLength(AppLocalizations l10n, num seconds) {
  final minutes = (seconds / 60).round();
  if (minutes < 60) return l10n.minutes(minutes);
  final h = minutes ~/ 60, m = minutes % 60;
  return m == 0 ? l10n.hours(h) : l10n.hoursMinutes(h, m);
}

/// A place in a class, as a player shows it: `05:07`, `1:05:07`.
String formatPosition(Duration position) {
  final h = position.inHours;
  final m = position.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = position.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}
