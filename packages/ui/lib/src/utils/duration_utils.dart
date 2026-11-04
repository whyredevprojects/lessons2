/// A class's length (audio duration in [seconds]), rounded to whole
/// minutes. The one length format every screen and shell uses.
String formatLength(num seconds) {
  final minutes = (seconds / 60).round();
  if (minutes < 60) return '$minutes min';
  final h = minutes ~/ 60, m = minutes % 60;
  return m == 0 ? '$h h' : '$h h $m min';
}
