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
| Age rating | No, or None, to every question: no web browsing, user content, messaging, social media, shared location, advertising, gambling, medical, violent or mature content. No parental controls or age assurance |

## App Privacy

| Field | Answer |
| --- | --- |
| Privacy policy | `https://archive.shiurim.torahlearningtools.com/about/privacy` |
| Data collection | **Data Not Collected** |

## Pricing and Availability

- Free: most of the texts' licenses don't allow commercial use.
- Everywhere but mainland China, where Apple asks for an AI content
  declaration (the notes are AI-made) and a security assessment.
- The European Union needs the account's trader status declared.

## App Review

- Sign-in required: No.
- Notes:

> The app plays recorded Torah classes and shows the Hebrew books they teach.
> It has no accounts, ads or purchases, and collects no data. To try it: Home,
> Seforim, Tanya, then any class; or Library, Tanya, Chapter 2, and press a
> line to hear it explained.
>
> Background audio is for listening to a class with the screen locked.
>
> The recordings are streamed from the archives that publish them, with
> permission. The books come from Sefaria, and each edition's license is
> credited under About. The class notes were written by AI ahead of time and
> are marked so in the app; the app itself calls no AI service.

- Apple can ask for proof of the right to distribute the recordings. Have it
  in writing from the sources.

## Encryption

`Info.plist` declares none beyond the system's HTTPS, so no question comes up
for each build.
