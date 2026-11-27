# text_shell

The text-library shell of the `lecture_app` workspace: an app that is about a
book opens on its text, plays classes from the lines they discuss, follows the
text while a class plays, and keeps the full class catalog as a secondary tab.

It reads the book in the published v1 format of
[shaar-hayichud-sections](https://github.com/yringler/shaar-hayichud-sections)
(chapter text with stable line IDs and per-chapter alignment indexes),
bundled for offline use and refreshed from the network.

Many classes talk for a while (an overview, a recap of the last class)
before they read their first line. Such a line shows where its class
starts, so a reader who plays from the text can hear the introduction too.

How the text is arranged and what the reader shows beside it vary between
apps, so they come from extensions an app passes in (a layout, reader
plugins: `lib/text_shell_plugin.dart`); the core arranges a chapter as plain
paragraphs. `packages/text_sections` is the layout for a book with labelled
sections.

See `CLAUDE.md` for its boundaries and how an app wires it.
