# CLAUDE.md — packages/class_notes

A class page plugin (`app_shell`'s `LecturePagePlugin`): notes on a class in
tabs beside its player. Reusable: it knows nothing of any app's data, and
the shell knows nothing of notes.

## Boundaries and invariants

- **The model (`lib/src/model.dart`) is neutral.** An app maps its own data
  onto it in its `ClassNotesSource`. Kinds of note that differ only in name
  (questions, stories, sources) are titled sections the app names, not types
  here; don't add an app's vocabulary.
- **Fallback between languages is the app's.** An edition is what a reader
  of one language sees, already resolved; each text carries the language it
  is really in, and is laid out in that direction inside the edition's.
- **Where the notes come from is said on every tab** (`NotesEdition.notice`),
  in the app's words.
- **What it takes from the shell** is `lecture_page_plugin.dart` only, and
  all playing goes through the page's scope. Tests may use more.
- Following the player rebuilds only what changes: the chapters listen to
  the position and rebuild when the chapter does.
- Everything is built as slivers, with lists lazy: a write-up is long.
- The language picked is saved per default language, by code, in a Hive box
  of its own (on users' devices: never rename it or a code).
- Tab names and the interface are English, like the rest of the shell.

No code generation: plain Riverpod providers, held by the plugin instance.

## Testing

`test/class_notes_plugin_test.dart` runs the plugin on the shell's real class
page with fake audio.
