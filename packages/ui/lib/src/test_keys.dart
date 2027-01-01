import 'package:flutter/widgets.dart';

/// Stable widget keys shared between production widgets and integration tests.
/// Single source of truth — rename here, not at every call site.
abstract class TestKeys {
  // Playback controls
  static const playPause = Key('playback_play_pause_button');
  static const skipForward = Key('playback_skip_forward_button');
  static const stopLecture = Key('playback_stop_button');
  static const autoplayToggle = Key('autoplay_toggle');
  static const skipBackward = Key('playback_skip_backward_button');
  static const nextPart = Key('playback_next_part_button');
  static const previousPart = Key('playback_previous_part_button');
  static const miniPlayer = Key('mini_player');
  static const miniPlayerTopic = Key('mini_player_topic');
  static const showTopics = Key('show_topics');
  static const topicsSheet = Key('topics_sheet');
  static const nowPlayingChip = Key('now_playing_chip');

  static const playerMenu = Key('player_menu');
  static const playerMenuSpeed = Key('player_menu_speed');

  // The sleep timer: the mini player's menu entry and running row, the class
  // page's button, and the sheet they open
  static const playerMenuSleepTimer = Key('player_menu_sleep_timer');
  static const sleepTimerBar = Key('sleep_timer_bar');
  static const sleepTimerButton = Key('sleep_timer_button');
  static const sleepTimerSheet = Key('sleep_timer_sheet');
  static const sleepTimerAdd = Key('sleep_timer_add');
  static const sleepTimerOff = Key('sleep_timer_off');
  static const sleepAtClassEnd = Key('sleep_at_class_end');
  static Key sleepAfter(int minutes) => Key('sleep_after_$minutes');

  // Which version of the audio plays (under a class's player)
  static const audioVersionNote = Key('audio_version_note');
  static const audioVersionAction = Key('audio_version_action');

  // Favorites
  static const favoriteToggle = Key('favorite_toggle_button');

  // Recents
  static const recentsViewAll = Key('recents_view_all_button');

  // Loading / error states
  static const contentLoading = Key('content_loading');
  static const contentError = Key('content_error');

  // Home
  static Key topLevelTile(String topLevelItemId) =>
      Key('home_top_level_tile_$topLevelItemId');
  static Key recentItemTile(String userTargetKey) =>
      Key('home_recent_item_tile_$userTargetKey');

  // Navigation tag screen
  static Key navigationChildTile(String userTargetKey) =>
      Key('nav_child_tile_$userTargetKey');

  // Series screen
  static Key seriesLectureTile(String lectureId) =>
      Key('series_lecture_tile_$lectureId');

  // A class page's tabs
  static const lectureTabs = Key('lecture_tabs');
  static Key lectureTab(String tabId) => Key('lecture_tab_$tabId');

  // "More" group (one per screen) and the extra-content notice
  static const moreGroupToggle = Key('more_group_toggle');
  static const extraContentNotice = Key('extra_content_notice');

  // Favorites screen
  static Key favoriteItemTile(String userTargetKey) =>
      Key('favorite_item_tile_$userTargetKey');

  // Recents screen (full list, distinct from home preview)
  static Key recentsItemTile(String userTargetKey) =>
      Key('recents_item_tile_$userTargetKey');

  // Picking several items of a list
  static const pickingBar = Key('picking_bar');
  static const startPicking = Key('start_picking');
  static Key pickable(String id) => Key('pickable_$id');

  // Bottom nav / NavigationRail destinations
  static const navHome = Key('nav_home');
  static const navSearch = Key('nav_search');
  static const navPlaylists = Key('nav_playlists');
  static const navGoals = Key('nav_goals');
  static const navFavorites = Key('nav_favorites');

  // AppBar actions
  static const downloadsAction = Key('app_bar_downloads_action');

  // AppScaffold's back button (shown while the current tab can go back)
  static const appBarBack = Key('app_bar_back');

  // The app's menu (a drawer) and what it opens
  static const menuButton = Key('app_bar_menu');
  static const menuFavorites = Key('menu_favorites');
  static const menuDownloads = Key('menu_downloads');
  static const menuSettings = Key('menu_settings');
  static const menuAbout = Key('menu_about');
  static const menuAccount = Key('menu_account');
  static const settingsAccount = Key('settings_account');

  // Signing in, and the account
  static const accountEmail = Key('account_email');
  static const accountCode = Key('account_code');
  static const accountPasskey = Key('account_passkey');

  // The languages of the classes: the app bar's button, and each choice
  static const languageFilter = Key('language_filter');
  static Key classLanguage(String code) => Key('class_language_$code');

  // Settings
  static const settingsAudioVersion = Key('settings_audio_version');
  static Key settingsLanguage(String code) => Key('settings_language_$code');
  static const settingsAutoplay = Key('settings_autoplay');

  // Downloads
  static const bulkDownloadBar = Key('bulk_download_bar');

  // Automatic downloads
  static const autoDownloadsEntry = Key('auto_downloads_entry');
  static const autoDownloadSwitch = Key('auto_download_switch');
  static const autoDownloadLookAhead = Key('auto_download_look_ahead');
  static const autoDownloadMaxKept = Key('auto_download_max_kept');
  static const autoDownloadWifiOnly = Key('auto_download_wifi_only');
  static const removeAutoDownloads = Key('remove_auto_downloads');

  // Breadcrumbs — indexed
  static Key breadcrumbItem(int index) => Key('breadcrumb_item_$index');

  // Page identity — mirror PageId.name in app_shell
  static Key page(String id) => ValueKey('page_$id');
}
