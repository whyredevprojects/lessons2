# playlists

Playlists, as a tab of an app on `app_shell`, of two kinds:

- **The listener's own**: classes they add from the library's pages, in the
  order they like. Kept on the device; no sign-in.
- **Made with AI**: someone signed in names a topic, and AI on a server chooses
  parts of classes about it. "Make another" makes one of other parts, for as
  long as there are some. They can be shared as a page on the site, exported
  as a JSON file, and saved as one of the listener's own. A search can be
  turned into one.

Either plays one class or part after another, on the lock screen too.

```dart
...playlistOverrides(
  store: await HivePlaylistStore.open(),
  source: (ref) => PlaylistServer(...), // the app's own
  classesUnder: (ref) => (page) async => [...], // the classes on a page
),
libraryConfigProvider.overrideWithValue(
  LibraryConfig(
    tabs: [classSearchTab(), playlistsTab()],
    itemsActions: const [AddToPlaylistAction()],
    underMiniPlayer: (_) => const BackToPlaylistBar(),
  ),
),
```

`PlaylistServer` speaks to the server the Chassidus archive runs
(`sites/apps/search` in the chassidus-archive repository, whose README says how
the parts are chosen).
