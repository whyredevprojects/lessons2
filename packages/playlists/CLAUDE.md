# CLAUDE.md — packages/playlists

The Playlists tab. Two kinds: the listener's own, of classes they add from the
library (`AddToPlaylistAction`), and those on a topic that AI chooses on a
server, of parts of classes. Both are played by `app_core`'s `ClassParts`.
`class_search`'s page offers to turn a search into one (`SearchOffers`).
Neither knows of this package.

## Boundaries and invariants

- **The two kinds stay apart.** One that AI made keeps its topic and can be
  asked for another; the listener's own can be renamed, reordered and added
  to. "Save to your playlists" makes a copy, and from then on neither follows
  the other. A search and the playlist made from it aren't linked either.
- **The listener's own are on the device alone**, and the tab says so: no
  account is needed for them, and signing out leaves them. Those of AI are
  with the account, on the server; of them the device keeps only what was
  heard, where the listener is up to and the languages last chosen
  (`PlaylistStore`; its box and keys are on users' devices).
- **Classes are added as they are on the page now.** A playlist doesn't follow
  the page they came from, as a goal does.
- **A new topic costs money**, so it is made on a tap alone, for someone
  signed in, and a suggested topic only fills the box. The limits are the server's. The one exception is another
  playlist at the end of the last, which is made only when the server said its
  parts were found already, and costs nothing.
- **Making one goes on without its page** (`PlaylistMaker`): who left is told
  when it is ready.
- **A part is heard when most of it was listened to**, not skipped. What was
  heard goes with each request, so that no part comes twice.
- Nothing is replaced: "Another playlist" adds one, and a playlist stays until
  the listener deletes it.
- **It is said that AI chose the parts and titled them**, on every playlist
  that has them, a saved copy too,
  with a way to report one inside the app (Google Play asks for it).
- **One is public only once the listener confirmed it**, with their topic in
  full before them (`class_search`'s `ShareAnswer`).
- A part whose class the app doesn't have stays in the list and is passed over
  in playing.
- When everything found was given, it says so, in which languages, and offers
  the others. Never ask for money there: the stores forbid it.
- Where the server has no AI, or can't be reached, the search doesn't offer to
  make one. The tab always does, and says what went wrong: a button that comes
  and goes looks broken.

No code generation: plain Riverpod providers.
