import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'hidden_player.g.dart';

/// The open class pages whose own player is scrolled out of view, by class
/// id, each with what brings it back. A shell hides its mini player on the
/// playing class's page, except while that page is in here.
@Riverpod(keepAlive: true)
class HiddenPlayers extends _$HiddenPlayers {
  @override
  Map<String, VoidCallback> build() => const {};

  void hide(String lectureId, VoidCallback show) =>
      state = {...state, lectureId: show};

  /// Does nothing once the app is torn down (a page's last word comes
  /// after its own disposal).
  void show(String lectureId) {
    if (ref.mounted && state.containsKey(lectureId)) {
      state = {...state}..remove(lectureId);
    }
  }
}
