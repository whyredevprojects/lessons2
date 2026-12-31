# playlists

Playlists on a topic, for the search tab of an app on `app_shell`. Someone
signed in types a topic and taps "Make a playlist"; AI on a server chooses
parts of classes about it, and they play one after another, on the lock screen
too. "Another playlist" makes one of other parts, for as long as there are
some. The listener can go on in the class of a part and come back, share a
playlist as a page on the site, delete it, and export it as a JSON file.

```dart
...playlistOverrides(
  store: await HivePlaylistStore.open(),
  source: (ref) => PlaylistServer(...), // the app's own
),
libraryConfigProvider.overrideWithValue(
  LibraryConfig(
    tabs: [classSearchTab(pages: playlistPages())],
    underMiniPlayer: (_) => const BackToPlaylistBar(),
  ),
),
```

`PlaylistServer` speaks to the server the Chassidus archive runs
(`sites/apps/search` in the chassidus-archive repository, whose README says how
the parts are chosen).
