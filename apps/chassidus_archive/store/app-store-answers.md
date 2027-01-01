# App Store Connect: what to answer

The answers for App Store Connect's forms, matching what the app does. What it
sends, and to where, is in [play-answers.md](play-answers.md); if that changes,
change both files, the privacy page and the forms together. The listing's text
is in `metadata/ios/`.

## App Information

| Field | Answer |
| --- | --- |
| Category | Education; second, Books |
| Content rights | Yes, it has third-party content, and has the rights to it |
| Age rating | 13+, as on Google Play. Infrequent for alcohol references (farbrengens, the Rambam's laws) and for mature or suggestive themes (the Rambam's laws, a class on intimacy); No, or None, to every other question. No parental controls or age assurance |

## App Privacy

| Field | Answer |
| --- | --- |
| Privacy policy | `https://archive.shiurim.torahlearningtools.com/about/privacy` |
| Data collection | **Search History**, for App Functionality, not linked to the person, not used for tracking. From someone who signs in, linked to them, for App Functionality, not used for tracking: **Email Address**, **User ID**, **Other User Content** (goals, favorites, the questions they asked the AI with its answers, and their playlists with the topics they typed), **Product Interaction** (what was heard, and where they stopped) and **Other Usage Data** (how many AI answers, playlists and goals they had) |

## Pricing and Availability

- Free: most of the texts' licenses don't allow commercial use.
- Everywhere but mainland China, where Apple asks for an AI content
  declaration (the notes are AI-made) and a security assessment.
- Trader status (European Union): non-trader, already declared for the account.

## App Review

- Sign-in required: No. It is optional, by a code sent to any email address.
- Notes:

> The app plays recorded Torah classes and shows the Hebrew books they teach.
> It has no ads or purchases. Signing in is optional (menu, Sign in: a code is
> sent to your email address), and syncs goals and favorites between devices;
> the account is deleted in the app under Account. What is typed in the search is sent to
> our server to find classes, with nothing about the person. To try it: Home,
> Seforim, Tanya, then any class; or Library, Tanya, Chapter 2, and press a
> line to hear it explained.
>
> Background audio is for listening to a class with the screen locked.
>
> The recordings are streamed from the archives that publish them, with
> permission. The books come from Sefaria, and each edition's license is
> credited under About. The class notes were written by AI ahead of time and
> are marked so in the app. The search finds classes by meaning with a language
> model, through our server. Someone signed in can also tap "Answer with AI":
> the question, with nothing about the person, goes through our server to
> Anthropic's Claude, as the app says beside the button. The answer is written
> only from the class notes, names the classes it rests on, is marked as written
> by AI, and can be reported under it. The person's questions and answers are kept
> with their account for 30 days, listed under the search box, where they can
> delete them. They can share an answer: once they confirm, it has a public page on
> our site, without their name, which they can take down and any reader can
> report. To try it: sign in, open the search, type a question.
>
> "Make one with AI", in the Playlists tab, and "Turn this into a playlist",
> beside the answer, send a topic the same way; the AI chooses
> parts of our classes about it, which play one after another. Playlists are
> kept with the account until deleted, and are shared, taken down and reported
> like the answers. Playlists a person puts together stay on the device.
>
> "Make a goal with AI", in the Goals tab, sends a topic the same way; the AI
> chooses whole classes of ours about it, and the person looks them over, and
> can report them, before they set them as a goal.

- Apple can ask for proof of the right to distribute the recordings. Have it
  in writing from the sources.

## Encryption

`Info.plist` declares none beyond the system's HTTPS, so no question comes up
for each build.
