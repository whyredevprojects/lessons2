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
| Age rating | 13+: infrequent alcohol references and infrequent mature or suggestive themes; none or no for the rest |

## App Privacy

| Field | Answer |
| --- | --- |
| Privacy policy | `https://emunas.com/privacy/` |
| Data collection | **Search History**, for App Functionality, not linked to the person, not used for tracking. From someone who signs in, linked to them, for App Functionality, not used for tracking: **Email Address**, **User ID**, **Other User Content** (goals, favorites) and **Product Interaction** (what was heard, and where they stopped) |

## Pricing and Availability

- Free: the license of the Tanya's text doesn't allow commercial use.
- Everywhere but mainland China, where Apple asks for an AI content
  declaration (the notes are AI-made) and a security assessment.

## App Review

- Sign-in required: No. It is optional, by a code sent to any email address.
- Notes:

> The app plays the recorded Torah classes of Rabbi Moshe Wolfson, of blessed
> memory, in English and Yiddish. It has no ads or purchases. Signing in is
> optional (menu, Sign in: a code is sent to your email address), and syncs
> goals and favorites between devices; the account is deleted in the app under
> Account. To try it: Home, Parsha, then any class; or the Tanya tab,
> chapter 3, and press a line to hear it explained.
>
> Background audio is for listening to a class with the screen locked.
>
> The recordings are used with permission. The text of the Tanya comes from
> Sefaria, credited under the text and in About. The class notes were written
> by AI ahead of time and are marked so in the app; the app itself calls no
> generative AI service. What is typed in the search is sent to our own server,
> which finds shiurim by meaning with a language model; it writes nothing.

- Apple can ask for proof of the right to distribute the recordings.

## Encryption

`Info.plist` declares none beyond the system's HTTPS, so no question comes up
for each build.
