# Google Play: what to answer

The answers for Play Console's forms, matching what the app does. If the app
starts collecting or sending anything new, change this file, the privacy page
and the forms together.

## What the app sends anywhere

Requests for files, with nothing about the person:

- `www.shaarhayichudresources.com` (ours, on Cloudflare): the class list, the
  text, its alignments with the classes, topics and study guides, and where
  the Chassidus Archive app can be had
- `media.shaarhayichudresources.com` (ours, on Cloudflare): the audio, when a
  class is played or downloaded
- Google Fonts: the two Hebrew typefaces, once each

**Only from someone who signs in**, which is optional: their email address goes
to `accounts.torahlearningtools.com` (the code is emailed through Resend), and
their goals, what they marked done, favorites, recents, places in classes and
listening settings go to `api.shiurim.torahlearningtools.com`, to show them on
their other devices. Both are ours, on Cloudflare. In a web preview the staging
servers get them instead.

Nothing else is fetched or sent. There are no third-party ads, analytics, crash reporting
or tracking, and no AI service is called: the study guides were written ahead
of time. Signed out, favorites, goals, recents, positions and settings stay on
the device, and downloads always do; Android may include them in the person's
own device backup.

## App content

| Form | Answer |
| --- | --- |
| Privacy policy | `https://www.shaarhayichudresources.com/privacy/`. Until 1.1.0 the store had the Inside Chassidus app's policy. The app links to it too, as Google Play requires: the menu, About, and the sign-in page |
| Ads | **Yes**, from 1.1.1: Google counts a small banner for one's other app as an ad ("house ads"), and the home page has one for the Chassidus Archive app. Change it when that version goes out. No again if the banner is off on Android |
| Sign in details | Yes, part of the app needs a sign-in: `app-review@torahlearningtools.com` and its code, which is not written down here. Instructions: "Sign-in is optional. Open the menu, Sign in, enter the email address, ask for a code, then type this code. It never changes and no email is needed." |
| Content rating | Category "Reference, News, or Educational"; No to every question |
| Target audience | 13–15, 16–17 and 18+. Including anyone under 13 puts the app under the Families policy |
| Appeals to children | No |
| News app, government app, financial features, health | No |
| Advertising ID | No |
| Data safety | Collects or shares any required user data: **Yes**, only from who signs in. Personal info: Email address and User IDs. App activity: App interactions (what was heard, and where they stopped) and Other user-generated content (goals, favorites). Each: collected, not shared (Cloudflare and Resend process it for the app); not processed ephemerally; optional; purpose: App functionality, and for the two of Personal info also Account management. Encrypted in transit: Yes. A way to ask for deletion: Yes, by the link below |
| Account creation | Yes, optional: "Username and other authentication" (an email address and an emailed code) |
| Delete account link | `https://accounts.torahlearningtools.com/delete`. In the app: Account, Delete account |

### Foreground service

Type: **Media playback** (`FOREGROUND_SERVICE_MEDIA_PLAYBACK`).

> Plays recorded Torah classes while the screen is off or another app is open.
> The user starts playback by pressing play on a class, and can pause or stop
> it at any time from the app, the notification or the lock screen.

Play asks for a link to a video of it: pressing play, leaving the app, and the
playback notification.

## The listing

Its text is only in Play Console. It says nothing about accounts, so sign-in
didn't change it. Website: `https://www.shaarhayichudresources.com`. Email:
`yrappdev@gmail.com`.
