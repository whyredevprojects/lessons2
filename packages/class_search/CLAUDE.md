# CLAUDE.md — packages/class_search

A search page for the lecture library shell. The app says what can be found
(`ClassSearchSource`); the page knows nothing of its catalog or its server.

## Boundaries and invariants

- **Names work with no connection**, at once; only what is said inside the
  classes is asked of the server, and only when the typing rests. With no
  connection the page says so in that section alone.
- **The server gets the question and nothing about who asks.** An app that
  adds this page sends something it didn't before: its privacy policy and
  store forms have to say so.
- **What the server finds, the app still decides**: classes its catalog
  doesn't have, or in a language the listener hides, are left out by the
  source.
- **It is said that AI found it**, on every list of places.
- An answer to an earlier question is never shown under a later one.

No code generation: plain Riverpod providers.
