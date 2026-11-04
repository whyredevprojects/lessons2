import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'from_start_offer.g.dart';

/// An earlier start offered for the class a line tap played: the class's
/// first line on the chapter comes well after its part on the chapter
/// begins (an intro, or the hand-off from the previous chapter).
@immutable
final class StartOffer {
  const StartOffer({
    required this.lectureId,
    required this.start,
    required this.lineStart,
    required this.until,
  });

  /// The class the offer is for.
  final String lectureId;

  /// Where the offer plays from: 0 for the class's start, else the start of
  /// its part on the chapter.
  final Duration start;

  /// Where the tapped line plays from.
  final Duration lineStart;

  /// Until when the offer stands: once playback is past it, it goes.
  final Duration until;

  /// How much earlier than the line the offer starts.
  Duration get earlier => lineStart - start;

  /// Whether the offer is the class's very start (else the start of its
  /// part on the chapter).
  bool get isClassStart => start == Duration.zero;

  @override
  bool operator ==(Object other) =>
      other is StartOffer &&
      other.lectureId == lectureId &&
      other.start == start &&
      other.lineStart == lineStart &&
      other.until == until;

  @override
  int get hashCode => Object.hash(lectureId, start, lineStart, until);
}

/// The [StartOffer] standing, shown as a button in the player area (the
/// site's "From start of class" button). It goes when taken, on the next
/// line tap, when another class is loaded, or, once playback has reached
/// the line, when playback is past [StartOffer.until] or before the offered
/// start; nothing else times it out.
@Riverpod(keepAlive: true)
class FromStartOffer extends _$FromStartOffer {
  /// Whether playback has reached the line since the offer, so the
  /// position from before the seek to the line doesn't count.
  bool _armed = false;

  @override
  StartOffer? build() {
    ref.listen(playbackProvider, (_, s) => _follow(s));
    return null;
  }

  /// Puts up [offer] (replacing any other) just as its class is asked to
  /// play from the line.
  void show(StartOffer offer) {
    _armed = false;
    state = offer;
  }

  void clear() {
    if (state != null) state = null;
  }

  /// Plays the offered start (the same class, playing) and takes the offer
  /// away.
  Future<void> take() async {
    final offer = state;
    if (offer == null) return;
    clear();
    if (ref.read(playbackProvider).currentLecture?.id != offer.lectureId) {
      return;
    }
    await ref.read(playbackProvider.notifier).playFrom(offer.start);
  }

  void _follow(PlaybackState s) {
    final offer = state;
    if (offer == null) return;
    if (s.currentLecture?.id != offer.lectureId || s.error != null) {
      return clear();
    }
    final pos = s.position;
    if (!_armed) {
      _armed = (pos - offer.lineStart).abs() < const Duration(seconds: 2);
      return;
    }
    if (pos > offer.until || pos < offer.start - const Duration(seconds: 1)) {
      clear();
    }
  }
}
