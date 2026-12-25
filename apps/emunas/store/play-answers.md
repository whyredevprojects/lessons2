# Google Play: what to answer

The answers for Play Console's forms, matching what the app does. If the app
starts collecting or sending anything new, change this file, the privacy page
and the forms together. The listing's text and images are in
`metadata/android/`.

## What the app sends anywhere

Only requests for audio files, to media.emunas.com (Cloudflare), when a class
is played or downloaded. Nothing else is fetched. There are no accounts, ads,
analytics, crash reporting or tracking. Favorites, recents, positions,
settings and downloads stay on the device; Android may include them in the
person's own device backup.

## App content

| Form | Answer |
| --- | --- |
| Privacy policy | `https://emunas.com/privacy/`, once it covers the app (below) |
| Ads | No |
| App access | All functionality is available without special access |
| Content rating | Category "Reference, News, or Educational"; No to every question |
| Target audience | 13–15, 16–17 and 18+. Including anyone under 13 puts the app under the Families policy |
| Appeals to children | No |
| News app, government app, financial features, health | No |
| Advertising ID | No |
| Data safety | Collects or shares any required user data: **No** |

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

A section for the privacy page on emunas.com, which today covers only the three
websites:

> **The Emunas app**
>
> The Emunas app for Android has no accounts, no ads and no tracking, and it
> doesn't count visits as the sites do. Your favorites, the classes you heard,
> your place in each one, your settings and your downloads are kept on your
> device and are never sent to us. If your device backs up its apps, for
> example to your Google account, they may be part of that backup. Deleting
> the app deletes them from the device; files you saved to a folder of your
> own stay there until you delete them.
>
> When you play or download a class, the app asks our server, media.emunas.com,
> for the audio file. As with any download, Cloudflare, which hosts it for us,
> sees your IP address and the file asked for in order to send it.
>
> Questions: admin@torahlearningtools.com.
