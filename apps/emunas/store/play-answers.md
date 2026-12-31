# Google Play: what to answer

The answers for Play Console's forms, matching what the app does. If the app
starts collecting or sending anything new, change this file, the privacy page
and the forms together. The listing's text and images are in
`metadata/android/`.

## What the app sends anywhere

Requests for audio files, to media.emunas.com (Cloudflare), when a class is
played or downloaded.

What is typed in the search, with the languages to look in, to
`analyze.emunas.com`, the server of our own site, on Cloudflare. A language
model that Cloudflare runs finds the shiurim near it in meaning. Nothing about
the person goes with it. The server keeps the result under the words for ten
minutes, for whoever searches the same, and doesn't log what was typed.

**Only from someone who signs in**, which is optional: their email address goes
to `accounts.torahlearningtools.com` (the code is emailed through Resend), and
their goals, what they marked done, favorites, recents, places in classes and
listening settings go to `api.shiurim.torahlearningtools.com`, to show them on
their other devices. Both are ours, on Cloudflare. In a web preview the staging
servers get them instead.

The catalog and notes are downloaded from `app-data.emunas.com` (ours, on
Cloudflare) when the app is first opened, and what is new in them later.
Nothing else is fetched or sent. There are no ads, analytics, crash reporting
or tracking. Signed out, favorites, goals, recents, positions and settings stay
on the device, and downloads always do; Android may include them in the
person's own device backup.

## App content

| Form | Answer |
| --- | --- |
| Privacy policy | `https://emunas.com/privacy/`. The app links to it too, as Google Play requires: the menu, About |
| Ads | No |
| App access | All functionality is available without special access |
| Content rating | Category "Reference, News, or Educational"; No to every question |
| Target audience | 13–15, 16–17 and 18+. Including anyone under 13 puts the app under the Families policy |
| Appeals to children | No |
| News app, government app, financial features, health | No |
| Advertising ID | No |
| Data safety | Collects or shares any required user data: **Yes**. App activity, In-app search history: collected, not shared (Cloudflare processes it for the app); not processed ephemerally; optional; purpose: App functionality. Encrypted in transit: Yes. Nothing says whose it was, so nobody can ask for it to be deleted. Only from who signs in: Personal info: Email address and User IDs. App activity: App interactions (what was heard, and where they stopped) and Other user-generated content (goals, favorites). Each: collected, not shared (Cloudflare and Resend process it for the app); not processed ephemerally; optional; purpose: App functionality, and for the two of Personal info also Account management. Encrypted in transit: Yes. A way to ask for deletion: Yes, by the link below |
| Account creation | Yes, optional: "Username and other authentication" (an email address and an emailed code) |
| Delete account link | `https://accounts.torahlearningtools.com/delete`. In the app: Account, Delete account |

### Foreground service

Type: **Media playback** (`FOREGROUND_SERVICE_MEDIA_PLAYBACK`).

> Plays recorded Torah classes while the screen is off or another app is open.
> The user starts playback by pressing play on a class, and can pause or stop
> it at any time from the app, the notification or the lock screen.

Play asks for a link to a video of it: pressing play, leaving the app, and the
playback notification.

`gplay preflight` reports an error for a second service, background_downloader's
`UIDTJobService` (`dataSync`). The app never starts it: it needs a permission
the app doesn't ask for, and downloads run through WorkManager instead.

## Store settings

| Field | Value |
| --- | --- |
| App or game | App |
| Category | Education |
| Price | Free |
| Website | `https://emunas.com` |
| Email | `admin@torahlearningtools.com` |

## Privacy text for the app

The section "The Emunas app" on https://emunas.com/privacy/, in English,
Yiddish and Hebrew. The text is in the emunas repository
(`packages/i18n/src/vocab/site-stats.ts`).
