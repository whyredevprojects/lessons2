String formatDuration(double seconds) {
  if (seconds == 0) return '';
  final minutes = seconds ~/ 60;
  if (minutes >= 60) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return '${hours}h ${mins}m';
  }
  return '$minutes min';
}

/// A class's length, rounded to whole minutes: `45 min`, `2 h`, `1 h 5 min`.
String formatLength(num seconds) {
  final minutes = (seconds / 60).round();
  if (minutes < 60) return '$minutes min';
  final h = minutes ~/ 60, m = minutes % 60;
  return m == 0 ? '$h h' : '$h h $m min';
}
