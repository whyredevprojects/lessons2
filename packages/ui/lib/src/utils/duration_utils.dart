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
