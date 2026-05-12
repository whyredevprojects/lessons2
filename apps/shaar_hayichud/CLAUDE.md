# CLAUDE.md — apps/shaar_hayichud

A second runnable Flutter app in the monorepo. Plays real audio from the
`shaarhayichud` CDN by parsing a bundled `assets/data.txt` into the shared
data model at startup.

## Purpose

`apps/shaar_hayichud` wires the same `app_shell` / `app_services` / `offline`
stack as `apps/demo`, but instead of `MockContentDataSource` it uses a
`ShaarHayichudContentDataSource` built from a parsed `data.txt`.

## Key files

- `lib/src/data_txt_parser.dart` — parses `data.txt` into `ParsedContent`
  (nav tags, series, lectures, top-level items). Pure Dart, no Flutter.
- `lib/src/shaar_hayichud_content_data_source.dart` — implements
  `ContentDataSource` backed by `ParsedContent`.
- `lib/bootstrap.dart` — loads the asset, runs the parser, inits Hive,
  and calls `runApp` with a `ProviderScope` override.
- `lib/main.dart` — thin entry point calling `bootstrapShaarHayichud()`.
- `lib/shaar_hayichud_app.dart` — `MaterialApp.router` with a deep-purple
  color seed so it looks distinct from the demo app.

## ID stability

Section IDs (`#`, `##`, `###`) are hardcoded in `data.txt` as a `:N` suffix on
each heading line (e.g. `### Introduction:1`). Lecture IDs are the filename.
Both are stable across reordering of the file.

## Platform scaffolding

The app was created as a Flutter package template with no platform folders.
Before `flutter run`, generate them once:

```sh
cd apps/shaar_hayichud
flutter create . --project-name shaar_hayichud --platforms=windows,android,web
```

## Running

```sh
cd apps/shaar_hayichud
flutter run
```
