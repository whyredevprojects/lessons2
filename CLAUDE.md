# CLAUDE.md — Repository Guide

This file gives Claude (and other contributors) a quick, opinionated map of the
`lecture_app` monorepo so changes can be made confidently without re-deriving the
architecture from scratch every time.

Always use Context7 mcp server to fetch library/API documentation, code-generation guidance, or setup/configuration steps — even without an explicit request, and even for well-known libraries.

Never use the ask tool or similar to ask me to choose, just print out any questions and stop.

## Documentation maintenance policy

**`CLAUDE.md` files give direction — where to look, what the package is for,
what invariants matter.** They must not inline implementation details that will
rot: function signatures, enum values, route tables that list every path,
parameter lists, file-by-file summaries, etc. Those belong in the code. If
changing the code would force you to change the doc, the doc was too specific.

Keep `CLAUDE.md` and `README.md` files in sync with intent: update them when a
package is added, renamed, or split, or when its purpose, boundaries, or
provider-override contract changes — not every time an internal detail shifts.

## Repository shape

This is a Melos-managed Dart/Flutter workspace.

```
lessons2/
├── apps/
│   ├── chassidus_archive/     # The Chassidus archive (app_shell): downloaded catalog, notes and seforim
│   ├── demo/                  # Flutter app entry point (runnable demo)
│   ├── emunas/                # Emunas: Harav Moshe Wolfson's shiurim (app_shell), downloaded catalog and notes
│   └── shaar_hayichud/        # Shaar HaYichud: the book's text first (text_shell), real CDN audio
├── packages/
│   ├── l10n/                  # The interface's words, in English and Hebrew, and its language rule
│   ├── data_models/           # Freezed/JSON models + ContentDataSource interface
│   ├── data_mock/             # In-memory mock ContentDataSource implementation
│   ├── app_services/          # Caching + local user state (Hive) services
│   ├── app_data/              # An app's data: downloaded on first launch, kept, brought up to date
│   ├── offline/               # Lecture download management (Hive + background_downloader)
│   ├── ui/                    # Pure, reusable Flutter widgets and screens
│   ├── app_core/              # Shell-independent Riverpod providers: playback, completions, favorites, downloads…
│   ├── app_shell/             # Lecture-library shell: GoRouter, pages, scaffold over app_core
│   ├── text_shell/            # Text-library shell: a book's text first, classes on its lines
│   ├── text_library/          # Many books in text_shell's reader: their home and nested contents
│   ├── text_sections/         # A text_shell layout: labelled, nested sections and their headings
│   ├── study_guide/           # A text_shell reader plugin: the study guide synced to the class
│   ├── goals/                 # What a listener sets out to learn: a tab, and "Set as goal" on the library's pages
│   ├── text_goals/            # Goals of a text's chapters: a goals kind and a text_shell reader plugin
│   ├── account/               # Sign-in, and what is saved synced between devices
│   ├── class_search/          # A search page for app_shell: names on the device, inside the classes from a server
│   ├── ai_goals/              # "Make a goal with AI" on the Goals tab: complete classes that a server chooses
│   ├── playlists/             # The Playlists tab: the listener's own, and those on a topic that AI makes on a server
│   └── class_notes/           # An app_shell class page plugin: notes on a class, in tabs by its player
├── pubspec.yaml               # Workspace root — lists packages; Melos scripts (analyze / format / build_runner)
└── analysis_options.yaml
```

## Dependency direction

Everything points inward from the app toward pure data:

```
goals ──> app_shell, app_core          (every app)
text_goals ──> goals, text_shell       (every app with a text)
ai_goals ──> goals, playlists            (the archive)
account ──> goals, text_goals, app_shell (every app but the demo)

demo (apps/demo)
  └── app_shell (a shell: routes + pages)
        ├── ui
        └── app_core (providers, playback)
              ├── app_services
              ├── offline
              └── data_models
  └── data_mock ──> data_models

emunas (apps/emunas)
  ├── class_notes (a class page plugin) ──> app_shell
  ├── class_search (the search page) ──> app_shell
  ├── app_shell
  ├── text_shell (the Tanya, as a tab: its contents and reader)
  ├── study_guide (beside the Tanya, filled from the classes' notes)
  ├── seforim_offline (the Tanya's text; its own repo)
  ├── app_data (downloads the catalog and notes)
  └── emunas_data (reads them; the emunas repo)

chassidus_archive (apps/chassidus_archive)
  ├── class_notes (a class page plugin) ──> app_shell
  ├── class_search (the search page) ──> app_shell
  ├── playlists (a tab, and an offer on the search page) ──> class_search, app_shell
  ├── ai_goals (a way to set a goal) ──> goals, playlists
  ├── app_shell
  ├── text_library (the seforim, as a tab) ──> text_shell
  ├── study_guide (beside the seforim, filled from the classes' notes)
  ├── app_data (downloads all of its data but the audio)
  └── chassidus_archive_data (reads it; the chassidus-archive repo)

shaar_hayichud (apps/shaar_hayichud)
  ├── text_sections (its layout of the text) ──> text_shell
  ├── study_guide (a reader plugin) ──> text_shell, app_core
  └── text_shell (routes + pages of its own)
        ├── app_shell's lecture-library pages (the Classes tab)
        ├── shaar_hayichud_data (the book's format; pub.dev)
        └── app_core, ui
```

- **`data_models`** has no dependencies on other workspace packages. It is the
  shared vocabulary: `Lecture`, `Series`, `NavigationTag`, `HomeData`,
  `UserTarget`, `FavoriteItem`, `RecentItem`, plus the `ContentDataSource`
  abstract interface.
- **`l10n`** has every shared package's words, in English and Hebrew, and what
  mixed text needs to read well in either direction. Everything that shows
  words depends on it, and it on nothing here. An app's own words stay in the
  app (`l10n.pick`).
- **`data_mock`** implements `ContentDataSource` with hard-coded lectures/series
  for development and demos.
- **`app_services`** provides `CachingContentDataSource` (decorator for any
  `ContentDataSource`) and `LocalUserStateDataSource` (Hive-backed favorites &
  recents).
- **`offline`** manages lecture audio downloads on-device. Uses `background_downloader`
  on IO platforms and a no-op stub on web via conditional imports.
- **`app_data`** downloads the data of an app that doesn't ship it, on the
  first launch and when there is something new, with the screen for it.
- **`ui`** contains presentation-only screens and widgets. No Riverpod, no
  routing — it takes callbacks and data in, emits events out.
- **`app_core`** holds everything stateful that does not depend on how an app
  is navigated: the Riverpod providers for content, playback (just_audio
  behind ports), saved positions, completions, favorites, recents, downloads and
  settings. It never imports a shell; shells change its behaviour by
  overriding providers.
- **`app_shell`** is the lecture-library shell (category → series → class):
  `GoRouter` config, the scaffold and the pages that bind `app_core`
  providers to `ui` screens. It re-exports `app_core`, and offers its pages
  and routes (`lecture_library.dart`) to a shell that shows the catalog as
  one of its tabs. An app adds to a class's page (notes, say) through its
  `LecturePagePlugin` slot, from a package of its own.
- **`text_shell`** is the text-library shell: a book's text is the main
  screen and classes attach to its lines. A shell is chosen per app; new
  kinds of app get a shell beside the others on the same core rather than
  modes inside an existing one. What varies in how an app reads its book
  (its layout, companion panes, their options) plugs into the shell's seam
  from packages of their own, used only by the apps that want them.
- **`text_library`** puts many books in that reader, for an app on the
  lecture shell: a home that lists them and contents as deep as they go.
- **`text_sections`** is such a package: the layout for a book with
  labelled, nested sections (headings readers can hide, the contents'
  outline).
- **`study_guide`** is a reader plugin on the same seam: a class series'
  study guide of the chapter beside the text, synced to the playing class,
  from the sections repo's public edition (`/data/v1/study/`), read with
  `shaar_hayichud_data`'s models, or from guides an app makes itself.
- **`class_notes`** is a plugin on `app_shell`'s class page slot: notes on a
  class (summary, chapters, write-up, lists) that an app maps onto its
  neutral model. For classes with notes but no text.
- **`class_search`** is a search tab for `app_shell`: the app supplies what
  can be found by name; what is said inside the classes comes from a server.
- **`playlists`** is a tab of playlists: the listener's own, of classes added
  from the library's pages, and those on a topic, of class parts that AI on
  that server chooses; a search can be turned into one. `app_core` plays the parts and knows nothing of playlists.
- **`goals`** is goals the listener sets from the library (a section, a
  series, classes picked from a page), with the tab that goes on with them:
  on `app_shell`'s tab and item-action seams and `app_core`'s lecture queue.
  Every app has it. The core counts no progress of its own.
- **`text_goals`** adds goals of a text's chapters, with a teacher's classes
  or without: a kind for `goals` and a plugin for `text_shell`.
- **`ai_goals`** lets AI on a server choose the classes of a goal, to look
  over before it is one. Only the archive has it; it builds on `goals` and
  `playlists`.
- **`account`** signs a listener in, for whoever wants to, and syncs what
  they saved through the `accounts` and `shiurim-api` Workers of the
  [torahlearningtools](https://github.com/yringler/torahlearningtools)
  repository. Nothing else here knows of accounts.
- **`demo`** constructs `MockContentDataSource` and `LocalUserStateDataSource`,
  overrides the corresponding providers in a `ProviderScope`, and runs
  `DemoApp`.
- **`emunas`** maps the catalog and notes of the
  [emunas](https://github.com/whyredevprojects/emunas) repository onto the
  lecture library, with a filter of the spoken languages and an AI-improved
  version of the audio. The data is downloaded (`packages/app_data`):
  [apps/emunas/README.md](apps/emunas/README.md).
- **`chassidus_archive`** maps the
  [chassidus-archive](https://github.com/yringler/chassidus-archive)
  repository's data (downloaded, `packages/app_data`) onto the lecture library, by
  speaker, sefer, calendar and topic, with the same language filter: [apps/chassidus_archive/README.md](apps/chassidus_archive/README.md).
- **`shaar_hayichud`** builds a `ShaarHayichudContentDataSource` from the
  catalog published by
  [shaar-hayichud-sections](https://github.com/yringler/shaar-hayichud-sections)
  (the source of truth for class content, durations and chapter text) and runs
  the text shell against real CDN audio. That repo publishes two pub.dev
  packages the app depends on: `shaar_hayichud_data` (the book's format) and
  `shaar_hayichud_snapshot` (the bundled data, so first launch works
  offline). Nothing from it is copied here; `pubspec.lock` pins both, and the
  app refreshes the data from the network in the background. Content edits
  happen in shaar-hayichud-sections, not here. No `data_mock`
  dependency.

## Releases

Store builds and web deploys are GitHub Actions workflows; shared steps
live in `.github/actions/` and the reusable `_android.yml` / `_ios.yml`.
Every build is the same app: there are no build-time flags or release
channels. How to run them: "Releasing" in
[apps/shaar_hayichud/README.md](apps/shaar_hayichud/README.md).

## Material

Material widgets and theming come from the `material_ui` package
(`package:material_ui/material_ui.dart`), not the framework's legacy
`package:flutter/material.dart`; the two define distinct, incompatible types.
Every package that imports it declares `material_ui` in its own pubspec.
Some dependencies still import the legacy library, but none of them renders
a widget in these apps that reads the legacy `Theme` or
`MaterialLocalizations`, so the apps don't use material_ui's (deprecated)
`MaterialUiCompatibilityBridge`. Wrap a subtree in it if a dependency's own
widget is ever shown.

## Interface language

Every app's interface is in English and Hebrew: the listener's choice in
Settings, else English on an English device and Hebrew on any other. A new
string goes in `packages/l10n` in both languages, never as a literal in a
widget: [packages/l10n/CLAUDE.md](packages/l10n/CLAUDE.md). It is a separate
thing from the languages the classes are in, which is app_shell's filter.

## Common workflows

From the repo root:

```sh
# Bootstrap / install dependencies across all workspace packages.
dart pub get                         # (workspace-aware in Dart 3.8+)
dart pub global run melos bootstrap  # optional, when Melos is installed

# Run generators for packages that use build_runner
# (data_models, app_services, app_core, app_shell, text_shell, offline all use generated files).
melos run build_runner

# Regenerate the interface's words after editing packages/l10n/arb.
(cd packages/l10n && flutter gen-l10n)

# Analyze / format everything.
dart run melos exec -- dart analyze
melos run format

# Run the demo app.
cd apps/demo && flutter run
```

## Code-generation footprint

Several packages contain generated files (`*.freezed.dart`, `*.g.dart`,
`hive_registrar.g.dart`, `hive_adapters.g.dart`). These are committed. After
editing annotated source files, re-run `melos run build_runner` from the repo
root before committing.

It runs one package at a time, dependencies first (the `build_runner` script
in the root `pubspec.yaml`): generators read the generated code of the
packages a package depends on, and run in parallel they silently generate
wrong output (Hive adapters that store no fields). Review a diff to
`hive_adapters.g.yaml` (Hive's field numbers, stored on users' devices)
before committing it.

- `data_models` — Freezed + `json_serializable`.
- `offline`, `app_services` — Freezed + Hive CE adapters.
- `app_core` — Riverpod generator + Freezed (for `PlaybackState`).
- `app_shell`, `text_shell`, `text_sections` — Riverpod generator.
- `l10n` — `flutter gen-l10n`, not build_runner.

## Testing

Each package has its own `test/` directory (where tests exist).
`packages/app_services/test/caching_content_data_source_test.dart` exercises the
caching decorator; `packages/app_core/test/` covers playback completion,
autoplay's next-lecture walk and completions. Run `flutter test` (or `dart test`) from the package
directory, or `melos exec -- flutter test` for all packages.

### Testing on a real deploy

Every push to a branch other than master builds `apps/shaar_hayichud` for
web and deploys it to Cloudflare Pages (`.github/workflows/branch-preview.yml`);
on a pull request the workflow also comments (or updates) the preview URL.
The URL is predictable without a PR: the branch name lowercased, every
character outside `a-z0-9._-` turned into `-`, then cut to its first 28
characters (Cloudflare's alias limit), as
`https://<alias>.lessons2.pages.dev`. For example,
`claude/follow-along-audio-sync-vbzl2m` → `claude-follow-along-audio-sy`.
To know when a new push is live, watch the PR for the preview comment (it
is updated per deploy), or check the GitHub Actions run.

A pull request that touches `apps/emunas` or a package also gets a preview
of that app, at `https://emunas-pr-<number>.lessons2.pages.dev`
(`.github/workflows/emunas-preview.yml`). `apps/chassidus_archive` has the same
at `https://archive-pr-<number>.lessons2.pages.dev`.

The deployed app can be driven with the pre-installed Playwright/Chromium:
launch with `proxy: {server: process.env.HTTPS_PROXY}` and
`--autoplay-policy=no-user-gesture-required` so CDN audio plays, use the
hash route (`/#/text/chapter_01`), and click `flt-semantics-placeholder`
after load to turn on the semantics tree. Lines currently followed are
`aria-selected="true"` there, and screenshots show the highlight.

## Per-package docs

Every package has its own `CLAUDE.md` with a focused map of that package, and a
`README.md` describing its purpose for human readers. When working inside a
package, read that package's `CLAUDE.md` first.
