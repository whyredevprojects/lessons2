# account

Signing in to a Torah Learning Tools account, and what the listener saved in
an app (goals, what is done, favorites, places in classes, a few settings)
synced between their devices. Optional: signed out, an app works as it did.

- Sign-in is a six-digit code by email, typed in the app, so it works on a
  phone with no browser. On Android 9 and iOS 16 and later a passkey
  (fingerprint, face or screen lock) can be added on the Account page, and
  then signs in without a code. So it can in the web app, in a browser that
  has passkeys, but not on the previews' addresses.
- The same email has a "Sign in" button that opens the app on Android and
  iPhone and signs in there.
- The account is one for all the apps; each app has its own saved data in it.
- What was on the device before the sign-in is put aside, and joins the
  account only when the listener says so: the device may be shared.
- Signing out takes the account's data off the device. What it hadn't sent
  yet waits there, unseen, for the next sign-in to the same account.

The servers are two Workers in the
[torahlearningtools](https://github.com/yringler/torahlearningtools)
repository: `apps/accounts` (who is it) and `apps/shiurim-api` (what they
saved).

```dart
final account = await AccountStore.open(
  SavedData(user: userState, goals: goals, marks: marks, languages: languages),
); // after the stores are opened, before anything reads them

libraryConfigProvider.overrideWithValue(
  LibraryConfig(
    menuItems: const [AccountMenuItem()],
    settingsItems: const [AccountSettingsItem()],
    fullPages: accountPages(),
  ),
),
...goalsOverrides(store: goals, note: accountGoalsNote),
...accountOverrides(
  store: account,
  api: AccountApi.forApp('emunas'), // the app's id on the servers
  name: 'Emunas',
),
// and around the app:
AccountHost(router: appRouterProvider, child: const EmunasApp())
```

A web build on a preview address (`*.lessons2.pages.dev`) or on localhost uses
the staging servers; everything else the real ones. For a local try of all of
it, run both Workers with `npm run dev`, serve the web build on port 8080 and
send the staging hosts to them.

See `CLAUDE.md` for the rules it keeps.
