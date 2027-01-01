# CLAUDE.md — packages/ai_goals

"Make a goal with AI" on the Goals tab: a topic in the listener's words, what
they know already and the languages go to a server, which chooses complete
classes in the order to learn them. What the listener keeps of them is a goal
of [`goals`](../goals/CLAUDE.md) like any other. That package has the seams
(`GoalMaker`, `goalsTab`'s routes, `GoalGroup`) and knows nothing of this one.

## Boundaries and invariants

- **Whole classes, and not parts**: those are
  [`playlists`](../playlists/CLAUDE.md). The languages to choose in, and why
  the server turns something down, are that package's; changed in one place
  they are changed in both.
- **Nothing is a goal until the listener looked it over**, and the goal says
  that AI chose it. What was chosen can be reported inside the app (Google
  Play asks for it).
- **Several classes on one maamar or chapter are one item**, a `GoalGroup`.
- **Looking goes on without the page** (`GoalMakingNotifier`), and what was
  found stays while a class of it is opened. Only Cancel stops it.
- **It costs money**, so it is asked only by a tap, for someone signed in. The
  limits are the server's.
- An item of the server's that this version doesn't know, or a class that the
  app's catalog doesn't have, is left out: the server may send other kinds of
  item later.
- With few classes it says so, and offers the other languages and another
  level. It never fills the list with classes that don't fit.
- The button is always on the tab, and the page says what went wrong: a button
  that comes and goes looks broken.

How the classes are chosen is the server's (chassidus-archive,
`sites/apps/search/README.md#goals`). No code generation.

## Testing

`test/ai_goals_test.dart` goes through it on the real lecture shell, over a
server that isn't there.
