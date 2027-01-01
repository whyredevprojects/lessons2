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

**Only when someone signed in taps "Answer with AI"**: the question goes with
their account's token to the same server, which passes the question and parts of
our class notes to Anthropic (Claude), with nothing about the person. The app
says so beside the button. The server keeps the question and its answer with the
account for 30 days, so that the person can come back to them, in the app and on
the site; they can delete them there at any time, one or all, and they go with
the account. If they share an answer, which the app asks them to confirm, the
question and the answer are public to whoever has the link, on our site, without
who asked, until they take it down, delete it or close the account. The link is
passed on by the device's own sharing. It keeps for two months how many answers the account had. The
answer is also kept, without the question and without who asked, for whoever
asks the same, until 30 days pass in which nobody does. An answer they report is
emailed to us with its question and kept 90 days, without who reported it.

**Only when someone signed in taps "Make a playlist"** (or, after a search,
"Turn this into a playlist"): the topic, and nothing
about the person, goes to Anthropic (Claude) the same way, with titles and
summaries of our class notes; the app says so beside the button. The server
keeps the topic and its playlists with the account until the person deletes
them, in the app, or closes the account. Which parts were heard is kept on the
device, and goes with a request for another playlist so that none comes twice;
the server doesn't keep it. A playlist they share, which the app asks them to
confirm, is public with its topic to whoever has the link, without who made it,
until they take it down, delete it or close the account. One they report is
emailed to us with its topic. A playlist they export is a file, made on the
device and passed on by its own sharing. Playlists they put together themselves
stay on the device.

**Only when someone signed in taps "Find classes"** in "Make a goal with AI":
the topic and how much they know, and nothing else about the person, go to
Anthropic (Claude) the same way, with titles and summaries of our class notes;
the app says so beside the button. The list of classes they finished goes to
our server with the request, so that none of those is chosen, and isn't kept.
The server keeps for two months how many goals the account asked for, and not
the topic. What they set is saved like their other goals. A choice they report,
inside the app, is emailed to us with its topic.

**Only from someone who signs in**, which is optional: their email address goes
to `accounts.torahlearningtools.com` (the code is emailed through Resend), and
their goals, what they marked done, favorites, recents, places in classes and
listening settings go to `api.shiurim.torahlearningtools.com`, to show them on
their other devices. Both are ours, on Cloudflare. In a web preview the staging
servers get them instead.

The catalog, notes and texts are downloaded from `app-data.shiurim.torahlearningtools.com`
(ours, on Cloudflare) when the app is first opened, and what is new in them later.
Nothing else is fetched or sent. A
link to a class's page, to the privacy policy, or to our page on searching with
one's own AI, opens in the browser. There
are no ads, analytics, crash reporting or tracking. Signed out, favorites,
goals, recents, positions and settings stay on the device, and downloads always
do; Android may include them in the person's own device backup.

**No link to a donation page, anywhere in the app.** Google Play lets an app take
donations outside its billing only for a tax-exempt organization, and Apple only
an approved nonprofit; Google blocked AnkiDroid's updates over one such link in
August 2026.

**"Want more?" sells nothing.** Someone who used up their own AI for the day or the
month is asked to email us if they would pay for more (`MoreAiInterest` in
`packages/app_shell`). There is no price, no way to pay and no link to one, in the
app or by email: both stores forbid leading to a payment outside their own billing.
If it is ever sold, it is through Google Play's billing and Apple's in-app purchase,
and the answers here change first. Most of the texts' licenses don't allow
commercial use, so check those first too.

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
| Data safety | Collects or shares any required user data: **Yes**. App activity, In-app search history: collected, not shared (the companies that process it do so for the app); not processed ephemerally; optional; purpose: App functionality. Encrypted in transit: Yes. Nothing says whose it was, so nobody can ask for it to be deleted. Only from who signs in: Personal info: Email address and User IDs. App activity: App interactions (what was heard, and where they stopped) and Other user-generated content (goals, favorites, the questions they asked the AI with its answers, and their playlists with the topics they typed), and Other actions (how many AI answers and playlists they had). Each: collected, not shared (Cloudflare and Resend process it for the app); not processed ephemerally; optional; purpose: App functionality, and for the two of Personal info also Account management. A way to ask for deletion: Yes, by the link below |
| Account creation | Yes, optional: "Username and other authentication" (an email address and an emailed code) |
| Delete account link | `https://accounts.torahlearningtools.com/delete`. In the app: Account, Delete account |

### AI-generated content

The answers are written by AI inside the app, so Google's AI-Generated Content
policy applies: every answer has "Report this answer" under it, and every
playlist a report in its menu, which work without leaving the app. Where reports are read:
chassidus-archive `sites/apps/search/README.md`.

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
