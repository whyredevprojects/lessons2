import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../test_keys.dart';

/// The automatic-downloads settings: the switch, how many classes to
/// download ahead and to keep, Wi-Fi only, and removing what was downloaded
/// automatically. The sliders and Wi-Fi switch are greyed while the feature
/// is off (their values are kept); removing works either way, since turning
/// the feature off keeps what it downloaded.
///
/// Slider changes are reported when a drag ends, not on every step.
class AutoDownloadSettingsScreen extends StatefulWidget {
  const AutoDownloadSettingsScreen({
    super.key,
    required this.enabled,
    required this.lookAhead,
    required this.maxKept,
    required this.wifiOnly,
    required this.autoDownloadCount,
    required this.onEnabledChanged,
    required this.onLookAheadChanged,
    required this.onMaxKeptChanged,
    required this.onWifiOnlyChanged,
    required this.onRemoveAll,
    this.lookAheadMax = 5,
    this.maxKeptMin = 2,
    this.maxKeptMax = 20,
  });

  final bool enabled;
  final int lookAhead;
  final int maxKept;
  final bool wifiOnly;

  /// How many automatic downloads are on the device (finished or not).
  final int autoDownloadCount;

  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<int> onLookAheadChanged;
  final ValueChanged<int> onMaxKeptChanged;
  final ValueChanged<bool> onWifiOnlyChanged;
  final VoidCallback onRemoveAll;

  final int lookAheadMax;
  final int maxKeptMin;
  final int maxKeptMax;

  @override
  State<AutoDownloadSettingsScreen> createState() =>
      _AutoDownloadSettingsScreenState();
}

class _AutoDownloadSettingsScreenState
    extends State<AutoDownloadSettingsScreen> {
  // Slider positions while dragging; null shows the setting.
  double? _lookAhead;
  double? _maxKept;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final lookAhead = (_lookAhead ?? w.lookAhead.toDouble()).round();
    final maxKept = (_maxKept ?? w.maxKept.toDouble()).round();
    final count = w.autoDownloadCount;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                l10n.autoDownloadIntro,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            SwitchListTile(
              key: TestKeys.autoDownloadSwitch,
              title: Text(l10n.automaticDownloads),
              subtitle: Text(l10n.autoDownloadDetail),
              value: w.enabled,
              onChanged: w.onEnabledChanged,
            ),
            ListTile(
              enabled: w.enabled,
              title: Text(l10n.downloadAhead),
              subtitle: Text(l10n.downloadAheadValue(lookAhead)),
            ),
            Slider(
              key: TestKeys.autoDownloadLookAhead,
              value: lookAhead.toDouble(),
              min: 0,
              max: w.lookAheadMax.toDouble(),
              divisions: w.lookAheadMax,
              label: '$lookAhead',
              onChanged: w.enabled
                  ? (v) => setState(() => _lookAhead = v)
                  : null,
              onChangeEnd: (v) {
                setState(() => _lookAhead = null);
                w.onLookAheadChanged(v.round());
              },
            ),
            ListTile(
              enabled: w.enabled,
              title: Text(l10n.keepUpTo),
              subtitle: Text(l10n.keepUpToValue(maxKept)),
            ),
            Slider(
              key: TestKeys.autoDownloadMaxKept,
              value: maxKept.toDouble(),
              min: w.maxKeptMin.toDouble(),
              max: w.maxKeptMax.toDouble(),
              divisions: w.maxKeptMax - w.maxKeptMin,
              label: '$maxKept',
              onChanged: w.enabled ? (v) => setState(() => _maxKept = v) : null,
              onChangeEnd: (v) {
                setState(() => _maxKept = null);
                w.onMaxKeptChanged(v.round());
              },
            ),
            SwitchListTile(
              key: TestKeys.autoDownloadWifiOnly,
              title: Text(l10n.wifiOnly),
              subtitle: Text(l10n.wifiOnlyDetail),
              value: w.wifiOnly,
              onChanged: w.enabled ? w.onWifiOnlyChanged : null,
            ),
            const Divider(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  key: TestKeys.removeAutoDownloads,
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: Text(l10n.removeAutoDownloads(count)),
                  onPressed: count > 0 ? w.onRemoveAll : null,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Text(
                l10n.ownDownloadsKept,
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
