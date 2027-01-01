import 'dart:math';

import '../providers/playback_state.dart';

/// Counts how much of the current class has been heard, in audio time, and
/// says once when it reaches [threshold].
///
/// Fed every [PlaybackState]. Only small forward steps of the position
/// while playing count: a seek jumps further than a step (or backwards), a
/// paused or loading player doesn't move, and the first state of a class
/// (which may jump to a resume point) only sets the starting point. Pausing
/// keeps the count; changing class resets it. Audio time means a class at
/// 2× reaches the threshold in half the wall time.
class ListeningTracker {
  ListeningTracker(this.threshold);

  final Duration threshold;

  /// The largest step of one position update counted at 1× (scaled by
  /// speed); position updates arrive far more often than this.
  static const maxStep = Duration(seconds: 2);

  String? _lectureId;
  Duration? _lastPosition;
  Duration _heard = Duration.zero;
  bool _reached = false;

  /// Whether the class [lectureId] has reached [threshold].
  bool hasReached(String? lectureId) =>
      lectureId != null && lectureId == _lectureId && _reached;

  /// Takes the next state; returns the class's id the first time it
  /// reaches [threshold], else null.
  String? add(PlaybackState state) {
    // A part of a class doesn't make the whole class worth downloading.
    final id = state.part == null ? state.currentLecture?.id : null;
    if (id != _lectureId) {
      _lectureId = id;
      // The first state of a class still carries the last class's position;
      // the next one sets the starting point.
      _lastPosition = null;
      _heard = Duration.zero;
      _reached = false;
      return null;
    }
    if (id == null) return null;
    final last = _lastPosition;
    _lastPosition = state.position;
    final counting = state.isPlaying && !state.isLoading && state.error == null;
    if (!counting || last == null) return null;
    final step = state.position - last;
    final limit = maxStep * max(1.0, state.speed);
    if (step > Duration.zero && step <= limit) _heard += step;
    if (!_reached && _heard >= threshold) {
      _reached = true;
      return id;
    }
    return null;
  }
}
