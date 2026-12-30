# CLAUDE.md — packages/account

Sign-in, and syncing what a listener saved. It sits on the other packages'
seams (`LibraryConfig`'s menu, settings and pages; the goals' note): neither
they nor the shells know of accounts, and an app without it loses nothing.

## Boundaries and invariants

- **The app's stores hold one person's data at a time.** Signing in or out
  swaps what is in them (`AccountStore`); the other's is put aside as a list
  of items. The stores, playback and an older version of the app need know
  nothing of it. A switch cut short is finished at the next start, so every
  step of one can be done over.
- **Edits are found, not reported.** The `Journal` has what the account has,
  and whatever the stores have otherwise is an edit; a thing that is missing
  was deleted. So data that was *lost* must be told from data deleted:
  `openWholeBox` says when a box was cut short. A new store has to do the
  same. The loss is remembered until `AccountStore.open` has seen to it.
- **Nothing awaits between noting edits and writing over them** (`_apply`): Hive
  has a change in memory at once, so a `SavedKind.write` must reach its store
  before its first `await`. What is being written is kept (`applying`) until
  both the stores and the journal are on the disk.
- **The player stops when the data it saves places in leaves**, and a
  browser's other tabs start again: they have the old data in memory.
- **What the app does by itself is no edit** (`Saved.sign`): a goal catching up
  with its pages must not beat a rename, or bring back a deleted goal. When a
  goal was last used is a thing of its own for the same reason.
- **The latest edit wins**, by time, for each thing whole; the server decides.
  A device's edit is always later than what it replaces, whatever its clock
  says.
- **Nothing of the device's own data is sent before the listener adds it.**
- **A failing server never signs anyone out**, only a 401 does, and then
  everything stays and waits.
- The token is in the app's own storage rather than the system's key store:
  it reads learning data and nothing else, and deleting the account takes a
  code from the email besides. If it ever opens more, move it.
- On the servers and on users' devices, never to be renamed: the kinds' ids,
  their values' keys, the boxes and theirs. A kind's value only gains keys. A
  kind this version doesn't know is left alone.
- **Nobody is asked to sign in.** It is offered in the menu, in Settings and by
  one line on the Goals tab, which can be dismissed for good.
- Passkeys are for the accounts site only so far. In an app they need the
  signing keys' fingerprints on torahlearningtools.com (Android) and an
  associated domain (iOS).

## Testing

`test/sync_test.dart` has two devices, on real Hive boxes, against the
servers' rules in memory (`test/support/fakes.dart`: keep them as
`shiurim-api`'s are). `test/account_app_test.dart` has the taps.
