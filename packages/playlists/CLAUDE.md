# CLAUDE.md — packages/playlists

Playlists of class parts on a topic, made from `class_search`'s page
(`SearchOffers`) and played by `app_core`'s `ClassParts`. Neither knows of
this package.

## Boundaries and invariants

- **The playlists are with the account, on the server**; the device keeps only
  what was heard of them, where the listener is up to and the languages last
  chosen (`PlaylistStore`; its box and keys are on users' devices).
- **A new topic costs money**, so it is made on a tap alone, for someone
  signed in. The limits are the server's. The one exception is another
  playlist at the end of the last, which is made only when the server said its
  parts were found already, and costs nothing.
- **A part is heard when most of it was listened to**, not skipped. What was
  heard goes with each request, so that no part comes twice.
- Nothing is replaced: "Another playlist" adds one, and a playlist stays until
  the listener deletes it.
- **It is said that AI chose the parts and titled them**, on every playlist,
  with a way to report one inside the app (Google Play asks for it).
- **One is public only once the listener confirmed it**, with their topic in
  full before them (`class_search`'s `ShareAnswer`).
- A part whose class the app doesn't have stays in the list and is passed over
  in playing.
- When everything found was given, it says so, in which languages, and offers
  the others. Never ask for money there: the stores forbid it.
- Where the server has no AI, or can't be reached, nothing offers to make one;
  those made before are still there.

No code generation: plain Riverpod providers.
