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
- **Following (`notes_follow.dart`)** is for the tabs that run through the
  whole class in order; the others neither mark nor scroll. Rules:
  - Nothing scrolls while the page's player is in view: on a phone both
    share one scroll view, and it must not leave from under a finger.
  - Only a scroll by hand stops it, with no timed return (a slow reader
    keeps the place). The part under way back in view, a tap on a note or
    the chip resumes it.
  - What is tapped stays where it is until the class moves on from it.
  - With a screen reader nothing scrolls by itself; the chip is offered.
  - What is under way goes by time, not by the page's order.
- A tab that follows rebuilds when the part under way changes, not on every
  tick, and lays out all its rows, so that any can be scrolled to exactly (a
  class has tens). The other lists are lazy.
- The language picked is saved per default language, by code, in a Hive box
  of its own (on users' devices: never rename it or a code).
- Tab names are in the interface's language. The notes are too, until the
  listener picks, only where the app asks for it
  (`ClassNotes.opensInInterfaceLanguage`).

No code generation: plain Riverpod providers, held by the plugin instance.

## Testing

`test/class_notes_plugin_test.dart` runs the plugin on the shell's real class
page with fake audio.
