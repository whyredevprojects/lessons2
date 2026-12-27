import 'package:l10n/l10n.dart';

/// How long ago [time] was. Computed at build time: it refreshes only
/// when its screen rebuilds for another reason — "Just now" / "2m ago" do not tick.
String relativeTime(AppLocalizations words, DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return words.justNow;
  if (diff.inHours < 1) return words.minutesAgo(diff.inMinutes);
  if (diff.inDays < 1) return words.hoursAgo(diff.inHours);
  if (diff.inDays == 1) return words.yesterday;
  if (diff.inDays < 7) return words.daysAgo(diff.inDays);
  if (diff.inDays < 30) return words.weeksAgo((diff.inDays / 7).floor());
  return '${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')}';
}
