# App Store Connect: what to answer

The answers for App Store Connect's forms that sign-in changes. What the app
sends, and to where, is in [play-answers.md](play-answers.md); if that changes,
change both files, the privacy page and the forms together. The listing's text
is only in App Store Connect.

## App Privacy

| Field | Answer |
| --- | --- |
| Privacy policy | `https://www.shaarhayichudresources.com/privacy/` |
| Data collection | From someone who signs in, linked to them, for App Functionality, not used for tracking: **Email Address**, **User ID**, **Other User Content** (goals, favorites) and **Product Interaction** (what was heard, and where they stopped) |

## App Review

- Sign-in required: No. It is optional. The reviewer's login on Google Play
  (`app-review@torahlearningtools.com` and its code) works here too; give it in
  the notes.
- Notes:

> The app shows the Hebrew text of Shaar Hayichud and plays recorded classes on
> it. It has no ads or purchases. Signing in is optional (menu, Sign in), and
> syncs goals and favorites between devices; the account is deleted in the app
> under Account. To try it: open chapter 1 and press play on a line.
>
> Background audio is for listening to a class with the screen locked.

## Encryption

`Info.plist` declares none beyond the system's HTTPS, so no question comes up
for each build.
