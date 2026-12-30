# Google Play: what to answer

The answers for Play Console's forms, matching what the app does. If the app
starts collecting or sending anything new, change this file, the privacy page
and the forms together. The listing's text and images are in
`metadata/android/`.

## What the app sends anywhere

Requests for audio files, when a class is played or downloaded, to
wherever its source keeps them:

- `media.heichalapp.com` (Heichal Menachem)
- `chassidus.torahlearningtools.com` (the archive's own copies)
- `us-east-1.linodeobjects.com`, `otzerhachassidus.com` (Otzer HaChassidus)
- `audio.zichronos.app`
- `anchor.fm`

What is typed in the search goes to `search.shiurim.torahlearningtools.com`,
the archive's own server, which passes it through OpenRouter to Google's
language model to find classes by meaning. Nothing about the person goes with
it. The server keeps the result under the words for a day, for whoever asks the
same.

Nothing else is fetched or sent: the catalog, notes, texts and fonts are in the app. A
link to a class's page, or to the privacy policy, opens in the browser. There
are no accounts, ads, analytics, crash reporting or tracking. Favorites,
recents, positions, settings and downloads stay on the device; Android may
include them in the person's own device backup.

## App content

| Form | Answer |
| --- | --- |
| Privacy policy | `https://archive.shiurim.torahlearningtools.com/about/privacy`. The app links to it too, as Google Play requires: the menu, About |
| Ads | No |
| App access | All functionality is available without special access |
| Content rating | Category "Reference, News, or Educational"; No to every question |
| Target audience | 13–15, 16–17 and 18+. Including anyone under 13 puts the app under the Families policy |
| Appeals to children | No |
| News app, government app, financial features, health | No |
| Advertising ID | No |
| Data safety | Collects or shares any required user data: **Yes**, one type: App activity, In-app search history. Collected, not shared (the companies that process it do so for the app); not processed ephemerally; optional; purpose: App functionality. Encrypted in transit: Yes. A way to ask for deletion: No, nothing says whose it was |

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
| Price | Free: most of the texts' licenses don't allow commercial use |
| Website | `https://archive.shiurim.torahlearningtools.com` |
| Email | `admin@torahlearningtools.com` |

## Before the first upload

- The app ID, `com.torahlearningtools.archive`, is permanent from then on.
- The privacy page has to be live, or the review fails.
- Google may ask for proof of the right to distribute the recordings. Have
  something in writing from the sources to answer with.
