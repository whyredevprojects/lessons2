import 'dart:async';

import '../data/text_settings.dart';
import '../providers/text_providers.dart';

/// Saves the place read ([TextSettings.lastRead]) a moment after it last
/// changed, so scrolling through the text writes once, not per frame.
class ReadingPlaceSaver {
  ReadingPlaceSaver(this._settings, {this.delay = const Duration(seconds: 1)});

  final TextSettingsNotifier _settings;
  final Duration delay;
  Timer? _timer;
  ReadingPlace? _unsaved;

  /// Saves [place] after [delay], unless another place comes first.
  void queue(ReadingPlace place) {
    _unsaved = place;
    _timer?.cancel();
    _timer = Timer(delay, _save);
  }

  void _save() {
    final place = _unsaved;
    _unsaved = null;
    if (place != null) _settings.setLastRead(place);
  }

  /// Saves a place still waiting, then stops. Called while the page is torn
  /// down, when providers can't change: the save runs just after.
  void dispose() {
    if (!(_timer?.isActive ?? false)) return;
    _timer!.cancel();
    final place = _unsaved;
    if (place == null) return;
    final settings = _settings;
    Future.microtask(() async {
      try {
        await settings.setLastRead(place);
      } on Object {
        // The app is shutting down (its providers are gone).
      }
    });
  }
}
