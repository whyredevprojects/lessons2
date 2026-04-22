import 'package:flutter/widgets.dart';

/// Stable widget keys shared between production widgets and integration tests.
/// Single source of truth — rename here, not at every call site.
abstract class TestKeys {
  // Playback controls
  static const playPause = Key('playback_play_pause_button');
  static const skipForward = Key('playback_skip_forward_button');
  static const skipBackward = Key('playback_skip_backward_button');
  static const miniPlayer = Key('mini_player');

  // Favorites
  static const favoriteToggle = Key('favorite_toggle_button');

  // Recents
  static const recentsViewAll = Key('recents_view_all_button');

  // Loading / error states
  static const contentLoading = Key('content_loading');
  static const contentError = Key('content_error');

  // Breadcrumbs — indexed
  static Key breadcrumbItem(int index) => Key('breadcrumb_item_$index');

  // Page identity — mirror PageId.name in app_shell
  static Key page(String id) => ValueKey('page_$id');
}
