import 'package:material_ui/material_ui.dart';

/// The player's progress bar: shows [position] within [duration] and seeks
/// on drag. Time runs left to right, whatever the language. Disabled while the length is unknown or [onSeek] is null.
class SeekSlider extends StatelessWidget {
  const SeekSlider({
    super.key,
    required this.position,
    required this.duration,
    this.onSeek,
    this.theme,
  });

  final Duration position;
  final Duration? duration;
  final ValueChanged<Duration>? onSeek;

  /// The slider theme, typically `SliderTheme.of(context).copyWith(…)`;
  /// the ambient one when null.
  final SliderThemeData? theme;

  @override
  Widget build(BuildContext context) {
    final total = duration?.inMilliseconds ?? 0;
    final progress = total > 0 ? position.inMilliseconds / total : 0.0;
    final seek = onSeek;
    final slider = Slider(
      value: progress.clamp(0.0, 1.0),
      onChanged: seek != null && total > 0
          ? (v) => seek(Duration(milliseconds: (v * total).round()))
          : null,
    );
    final data = theme;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: data == null ? slider : SliderTheme(data: data, child: slider),
    );
  }
}
