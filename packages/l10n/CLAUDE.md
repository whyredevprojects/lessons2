# CLAUDE.md — packages/l10n

The interface's two languages: their words (`arb/`, generated into
`lib/src/generated/`, committed), which one a device gets
(`InterfaceLanguage`), and marks for mixed text (`src/bidi.dart`).

## Rules

- **English on an English device, Hebrew on any other**, by the device's first
  language alone: most devices list English somewhere. The apps' Android
  `values-yi` resources are there so that Android reports a Yiddish device's
  first language as it is.
- **Every string is in both files**, with its placeholders
  (`test/l10n_test.dart`). A sentence is one string with placeholders, never
  pieces joined in code: Hebrew orders them otherwise. Counts are plurals.
- **An app's own words stay in the app**, both languages side by side
  (`l10n.pick(en:, he:)`). Here goes what the shared packages show.
- Hebrew is worded without a gender (`הורדה`, not `הורד`), in plain language.
- **What isn't translated**: titles of classes and series, notes and study
  guides, the books' text, credits and licenses.
- Text from the data is marked where it could be reordered: `directed` for a
  title by itself, `isolated` within a sentence, `joinIsolated` for a line of
  parts, `InterfaceDirection` for the interface inside a book's text.
- In code without a context, take the words as a parameter, or watch
  app_core's `interfaceWordsProvider`. `englishWords` is for tests and for
  what no reader sees.
