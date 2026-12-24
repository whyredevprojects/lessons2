# class_notes

Notes on a class, in tabs on its page of the lecture-library shell
(`packages/app_shell`): Summary, Chapters, Write-up and More. For any app
whose classes have notes but not necessarily a text: the app supplies the
notes, and a class without any keeps the plain page.

- Tapping anything with a time plays the class from there.
- Chapters and the Write-up follow the class: the part under way is marked
  and, once the player is scrolled away, kept in view. A scroll by hand
  stops that; "Now playing" brings it back.
- Notes may come in several languages, left to right or right to left, with
  a switch between them. The language picked is remembered.
- A tab with nothing in it is not shown.

An app implements `ClassNotesSource`, mapping its data onto `ClassNotes`,
and adds the plugin:

```dart
final notes = ClassNotesPlugin(
  source: MyNotesSource(),
  languages: await HiveNotesLanguageStore.open(), // after Hive's init
);

libraryConfigProvider.overrideWithValue(
  LibraryConfig(lecturePagePlugins: [notes]),
);
```

See `CLAUDE.md` for its boundaries.
