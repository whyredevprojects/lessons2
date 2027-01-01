# CLAUDE.md — packages/class_search

A search tab for the lecture library shell. The app says what can be found
(`ClassSearchSource`); the page knows nothing of its catalog or its server.

## Boundaries and invariants

- **What is found opens over the search**, in its own tab: Back returns to the
  results, and they stay while other tabs are visited.
- **The empty page says what the search can do**, with questions to try: the
  tab says only "Search", because names are found without AI and an answer
  can't always be had. A question to try has to find good classes: check it
  against the server before changing one.
- **Names work with no connection**, at once; only what is said inside the
  classes is asked of the server, and only when the typing rests. With no
  connection the page says so in that section alone.
- **The search sends the question and nothing about who asks** (an answer is
  asked for with the account's token, for its limits). An app that
  adds this page sends something it didn't before: its privacy policy and
  store forms have to say so.
- **How much can be searched inside so far is said before a search**
  (`ClassSearchSource.covered`), counted from the app's own data. How to help
  pay for more is said on the sites only.
- **What the server finds, the app still decides**: classes its catalog
  doesn't have, or in a language the listener hides, are left out by the
  source.
- **It is said that AI found it**, on every list of places.
- **An answer with AI is only written on a tap**, for someone signed in: it
  costs money. The server keeps the limits; the page says what it says. The
  package knows nothing of accounts: the app gives it `ClassAnswers`.
- Every source of an answer is listed, also one the app can't play or whose
  language is hidden: the answer rests on it.
- When answers have run out it is said why, until when, and that one's own AI
  can search the classes. Never ask for money there: the stores forbid it.
- Where the server has no answers, or can't be reached, nothing is said of
  them.
- **An answer is public only once the listener confirmed it**, with their
  question in full before them: it may say something private. What is public is
  said to be so wherever it is listed, with a way to take it down, and never
  leaves the list while it is public. The link is the site's, not the app's.
- **"This week's parsha" is the server's to work out** (`FoundInside.searchedFor`):
  the page says what was searched for, and an answer is kept and shared under
  that name, never under words that mean another parsha a week later.
- An answer to an earlier question is never shown under a later one.
- **More can be offered on what was typed** through `SearchOffers`, by a
  package that this one doesn't know (playlists).
- **What a listener asked is theirs for 30 days**, on the server with their
  account, so the site and the app list the same. A question that was answered
  before shows that answer, however it got into the box, and asks nothing.
  Something is said to be deleted only once the server says so.

No code generation: plain Riverpod providers.
