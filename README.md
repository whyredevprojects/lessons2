# lecture_app

A Flutter lecture-streaming application organised as a Dart/Flutter
[Melos](https://melos.invertase.dev/) monorepo. The code is split into small,
focused packages that compose into a runnable demo app under `apps/demo`.

## Layout

```
lessons2/
├── apps/
│   ├── demo/                  Runnable Flutter demo app
│   └── shaar_hayichud/        Shaar HaYichud: the book's text first (text_shell), real CDN audio
└── packages/
    ├── data_models/           Freezed models and the ContentDataSource interface
    ├── data_mock/             In-memory mock ContentDataSource for development
    ├── app_services/          Caching decorator + Hive-backed user state (favorites, recents, resume positions)
    ├── offline/               On-device lecture download management
    ├── ui/                    Pure Flutter widgets and screens (no Riverpod, no routing)
    ├── app_core/              Shell-independent providers: playback, completions, favorites, downloads, settings
    ├── app_shell/             Lecture-library shell: GoRouter, pages and scaffold over app_core
    ├── text_shell/            Text-library shell: a book's text first, classes on its lines
    ├── text_sections/         A text_shell layout: labelled, nested sections and their headings
    ├── goals/                 What a listener sets out to learn: a tab, and "Set as goal" on the library's pages
    ├── text_goals/            Goals of a text's chapters, with a teacher's classes or without
    └── class_notes/           An app_shell class page plugin: notes on a class, in tabs by its player
```

Each package has its own `README.md` with more detail.

## Architecture at a glance

- **`data_models`** is the shared vocabulary (lectures, series, navigation
  tags, user state) and defines the `ContentDataSource` interface that the rest
  of the app consumes.
- **`data_mock`** provides a deterministic in-memory implementation of
  `ContentDataSource` so the demo app can run without a backend.
- **`app_services`** layers caching on top of any `ContentDataSource` and
  persists favorites, recents, and per-lecture resume positions in Hive.
- **`offline`** downloads lecture audio to the device so it can be played back
  without a network connection.
- **`ui`** contains pure, dumb widgets and screens — they take data and
  callbacks and emit events. Easy to preview in isolation.
- **`app_core`** holds the state every app needs whatever its navigation:
  Riverpod providers for content, playback, resume positions, completions,
  favorites, recents and downloads.
- **`app_shell`** is the lecture-library shell: `GoRouter` configuration and
  page-level widgets that bind `app_core` providers to `ui` screens.
- **`text_shell`** is the text-library shell, also over `app_core`: a book's
  text is the main screen and classes attach to its lines, with the lecture
  library as a secondary tab. What varies in how an app reads its book plugs
  into its seam from packages of their own.
- **`text_sections`** is such a package: the layout for a book with
  labelled, nested sections (headings readers can hide, the contents'
  outline).
- **`class_notes`** is a plugin for `app_shell`'s class page: notes on a class
  (summary, chapters, write-up, lists), supplied by the app.
- **`goals`** and **`text_goals`** are goals the listener sets, of classes and
  of a text's chapters, over the shells' seams.
- **`apps/demo`** constructs the concrete data sources (mock content + local
  user state) and runs the app.
- **`apps/shaar_hayichud`** reads the catalog and chapter text published by
  shaar-hayichud-sections and runs the text shell, with the sections layout,
  against real CDN audio.

The dependency direction flows inward — `apps/demo` depends on `app_shell`,
which depends on `ui` and `app_core`, which depends on `app_services`,
`offline`, and `data_models`. `apps/shaar_hayichud` depends on `text_shell`
and `text_sections` (which depends on `text_shell`); `text_shell` depends on
`app_shell` (whose pages it mounts as the Classes tab) and `app_core`.

## Getting started

Prerequisites: Flutter 3.38+ with the Dart 3.8+ SDK.

```sh
# Fetch dependencies for the whole workspace.
dart pub get

# Regenerate Freezed / json_serializable / Hive / Riverpod generated files.
dart pub global activate melos
melos bootstrap
melos run build_runner

# Run the demo app.
cd apps/demo
flutter run
```

## Development scripts

Defined in the root `pubspec.yaml` (`melos:` section):

- `melos run analyze` — run `dart analyze` across every package.
- `melos run format`  — run `dart format` across every package.
- `melos run build_runner` — run the build_runner for every package that needs
  code generation, one package at a time in dependency order.

## Documentation

Every package (and the root) has both a `README.md` (for human readers) and a
`CLAUDE.md` (a focused map of the package for AI assistants and new
contributors). When making changes, keep the corresponding Markdown docs
up-to-date — see the root `CLAUDE.md` for the policy.
