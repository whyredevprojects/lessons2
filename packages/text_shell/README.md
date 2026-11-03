# text_shell

The text-library shell of the `lecture_app` workspace: an app that is about a
book opens on its text, plays classes from the lines they discuss, follows the
text while a class plays, and keeps the full class catalog as a secondary tab.

It reads the book in the published v1 format of
[shaar-hayichud-sections](https://github.com/yringler/shaar-hayichud-sections)
(chapter text with stable line IDs, per-chapter alignment indexes,
transcripts, outlines), bundled for offline use and refreshed from the
network.

See `CLAUDE.md` for its boundaries and how an app wires it.
