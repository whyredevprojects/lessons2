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
│   ├── demo/                  # Flutter app entry point (runnable demo)
│   └── shaar_hayichud/        # Shaar HaYichud: the book's text first (text_shell), real CDN audio
├── packages/
│   ├── data_models/           # Freezed/JSON models + ContentDataSource interface
│   ├── data_mock/             # In-memory mock ContentDataSource implementation
│   ├── app_services/          # Caching + local user state (Hive) services
│   ├── offline/               # Lecture download management (Hive + background_downloader)
│   ├── ui/                    # Pure, reusable Flutter widgets and screens
│   ├── app_core/              # Shell-independent Riverpod providers: playback, progress, favorites, downloads…
│   ├── app_shell/             # Lecture-library shell: GoRouter, pages, scaffold over app_core
│   ├── text_shell/            # Text-library shell: a book's text first, classes on its lines
│   ├── text_sections/         # A text_shell layout: labelled, nested sections and their headings
│   ├── study_guide/           # A text_shell reader plugin: the study guide synced to the class
│   └── feature_flags/         # Build-time flags (release channel, the study beta's closed-beta gate)
├── tool/ci/                   # The build and deploy gate's scripts, used by .github/workflows
├── pubspec.yaml               # Workspace root — lists packages; Melos scripts (analyze / format / build_runner)
└── analysis_options.yaml
```

## Dependency direction

Everything points inward from the app toward pure data:

```
demo (apps/demo)
  └── app_shell (a shell: routes + pages)
        ├── ui
        └── app_core (providers, playback)
              ├── app_services
              ├── offline
              └── data_models
  └── data_mock ──> data_models

shaar_hayichud (apps/shaar_hayichud)
  ├── feature_flags (build-time flags; pure Dart, no dependencies)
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
- **`data_mock`** implements `ContentDataSource` with hard-coded lectures/series
  for development and demos.
- **`app_services`** provides `CachingContentDataSource` (decorator for any
  `ContentDataSource`) and `LocalUserStateDataSource` (Hive-backed favorites &
  recents).
- **`offline`** manages lecture audio downloads on-device. Uses `background_downloader`
  on IO platforms and a no-op stub on web via conditional imports.
- **`ui`** contains presentation-only screens and widgets. No Riverpod, no
  routing — it takes callbacks and data in, emits events out.
- **`app_core`** holds everything stateful that does not depend on how an app
  is navigated: the Riverpod providers for content, playback (just_audio
  behind ports), saved positions, progress, favorites, recents, downloads and
  settings. It never imports a shell; shells change its behaviour by
  overriding providers.
- **`app_shell`** is the lecture-library shell (category → series → class):
  `GoRouter` config, the scaffold and the pages that bind `app_core`
  providers to `ui` screens. It re-exports `app_core`, and offers its pages
  and routes (`lecture_library.dart`) to a shell that shows the catalog as
  one of its tabs.
- **`text_shell`** is the text-library shell: a book's text is the main
  screen and classes attach to its lines. A shell is chosen per app; new
  kinds of app get a shell beside the others on the same core rather than
  modes inside an existing one. What varies in how an app reads its book
  (its layout, companion panes, their options) plugs into the shell's seam
  from packages of their own, used only by the apps that want them.
- **`text_sections`** is such a package: the layout for a book with
  labelled, nested sections (headings readers can hide, the contents'
  outline).
- **`study_guide`** is a reader plugin on the same seam: a class series'
  study guide of the chapter beside the text, synced to the playing class,
  from the sections repo's public edition (`/data/v1/study/`: the series
  whose teacher allowed publication), or, in the closed beta only (behind
  `studyBetaEnabled`), its unlisted `/data/study-beta/v1/study/` export of every
  series, in the same shape; both read with `shaar_hayichud_data`'s models.
- **`feature_flags`** is the one place build-time flags are read (the
  release channel, the study beta's closed-beta gate); see "Build flags and
  the closed beta" below.
- **`demo`** constructs `MockContentDataSource` and `LocalUserStateDataSource`,
  overrides the corresponding providers in a `ProviderScope`, and runs
  `DemoApp`.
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

## Build flags and the closed beta

Build-time flags (`--dart-define`) are read in `packages/feature_flags` and
nowhere else, and only `tool/ci/flutter_build.sh` sets them, from the
build's release channel. Every build has the study guide's public edition;
the study beta (every series, including those whose teacher hasn't allowed
publication) is compiled in only for the `closed-beta` channel (Google Play's `alpha` track, reserved for it, and
TestFlight's internal testers) and the `preview` channel (the branch
previews: unlisted URLs, so the owner can review the UI; only
`branch-preview.yml` builds it). Production web, the store releases and
local release builds can't have it, and `tool/ci/verify_gate.sh` fails any
of their builds that does. `ci.yml` runs the gate's lint and probe with the
workspace's analysis and tests on every PR. Workflows never run
`flutter build` directly; shared steps live in `.github/actions/` and the
reusable `_android.yml` / `_ios.yml`. How to cut a beta, and why no other
path can ship the beta: "Closed beta" in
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

## Common workflows

From the repo root:

```sh
# Bootstrap / install dependencies across all workspace packages.
dart pub get                         # (workspace-aware in Dart 3.8+)
dart pub global run melos bootstrap  # optional, when Melos is installed

# Run generators for packages that use build_runner
# (data_models, app_services, app_core, app_shell, text_shell, offline all use generated files).
melos run build_runner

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

## Testing

Each package has its own `test/` directory (where tests exist).
`packages/app_services/test/caching_content_data_source_test.dart` exercises the
caching decorator; `packages/app_core/test/` covers playback completion,
autoplay's next-lecture walk and progress. Run `flutter test` (or `dart test`) from the package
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
