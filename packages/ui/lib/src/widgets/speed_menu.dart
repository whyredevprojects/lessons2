import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// The playback speeds offered by [SpeedMenu].
const playbackSpeeds = [0.75, 1.0, 1.25, 1.5, 2.0];

/// A speed as shown to the listener: `1×`, `1.25×`.
String formatSpeed(double speed) =>
    speed == speed.truncateToDouble() ? '${speed.toInt()}×' : '$speed×';

/// The entries of a menu of [playbackSpeeds].
List<PopupMenuEntry<double>> speedMenuItems() => [
  for (final s in playbackSpeeds)
    PopupMenuItem(
      value: s,
      child: Text(formatSpeed(s), textDirection: TextDirection.ltr),
    ),
];

/// A menu of [playbackSpeeds]; [builder] draws the button from the current
/// speed's label. Disabled when [onSetSpeed] is null.
class SpeedMenu extends StatelessWidget {
  const SpeedMenu({
    super.key,
    required this.speed,
    this.onSetSpeed,
    required this.builder,
  });

  final double speed;
  final ValueChanged<double>? onSetSpeed;
  final Widget Function(String label) builder;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<double>(
      initialValue: speed,
      onSelected: onSetSpeed,
      enabled: onSetSpeed != null,
      tooltip: context.l10n.playbackSpeed,
      child: builder(formatSpeed(speed)),
      itemBuilder: (_) => speedMenuItems(),
    );
  }
}
