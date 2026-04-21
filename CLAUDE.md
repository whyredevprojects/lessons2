# CLAUDE.md — Repository Guide

This file gives Claude (and other contributors) a quick, opinionated map of the
`lecture_app` monorepo so changes can be made confidently without re-deriving the
architecture from scratch every time.

## Documentation maintenance policy

**All `CLAUDE.md` and `README.md` files in this repository must be kept
up-to-date whenever the surrounding code changes.** That includes:

- The root `CLAUDE.md` (this file) and root `README.md`.
- Every `CLAUDE.md` and `README.md` inside `apps/*` and `packages/*`.

When you add, remove, rename, split, or substantially change a package — or any
public API, provider, route, model, or top-level file within a package — update
the relevant `CLAUDE.md` and `README.md` in the same change. Treat the docs as
part of the code: if they go stale, future sessions will make wrong assumptions.
If you are unsure whether a change warrants a doc update, err on the side of
updating.

## Repository shape

This is a Melos-managed Dart/Flutter workspace.

```
lessons2/
├── apps/
│   └── demo/                  # Flutter app entry point (runnable demo)
├── packages/
│   ├── data_models/           # Freezed/JSON models + ContentDataSource interface
│   ├── data_mock/             # In-memory mock ContentDataSource implementation
│   ├── app_services/          # Caching + local user state (Hive) services
│   ├── offline/               # Lecture download management (Hive + background_downloader)
│   ├── ui/                    # Pure, reusable Flutter widgets and screens
│   └── app_shell/             # Riverpod providers, GoRouter, pages wiring it all together
├── pubspec.yaml               # Workspace root — lists packages
├── melos.yaml                 # Melos scripts (analyze / format / build_runner)
└── analysis_options.yaml
```

## Dependency direction

Everything points inward from the app toward pure data:

```
demo (apps/demo)
  └── app_shell
        ├── ui
        ├── app_services
        ├── offline
        └── data_models
  └── data_mock ──> data_models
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
- **`app_shell`** is the glue: Riverpod providers, `GoRouter` config, and pages
  that bind providers to `ui` screens.
- **`demo`** constructs `MockContentDataSource` and `LocalUserStateDataSource`,
  overrides the corresponding providers in a `ProviderScope`, and runs
  `DemoApp`.

## Common workflows

From the repo root:

```sh
# Bootstrap / install dependencies across all workspace packages.
dart pub get                         # (workspace-aware in Dart 3.8+)
dart pub global run melos bootstrap  # optional, when Melos is installed

# Run generators for packages that use build_runner
# (data_models, app_services, app_shell, offline all use generated files).
melos run build_runner

# Analyze / format everything.
melos run analyze
melos run format

# Run the demo app.
cd apps/demo && flutter run
```

## Code-generation footprint

Several packages contain generated files (`*.freezed.dart`, `*.g.dart`,
`hive_registrar.g.dart`, `hive_adapters.g.dart`). These are committed. After
editing annotated source files, re-run `melos run build_runner` from the repo
root before committing.

- `data_models` — Freezed + `json_serializable`.
- `offline`, `app_services` — Freezed + Hive CE adapters.
- `app_shell` — Riverpod generator + Freezed (for `PlaybackState`).

## Testing

Each package has its own `test/` directory (where tests exist).
`packages/app_services/test/caching_content_data_source_test.dart` exercises the
caching decorator. Run `flutter test` (or `dart test`) from the package
directory, or `melos exec -- flutter test` for all packages.

## Per-package docs

Every package has its own `CLAUDE.md` with a focused map of that package, and a
`README.md` describing its purpose for human readers. When working inside a
package, read that package's `CLAUDE.md` first.
