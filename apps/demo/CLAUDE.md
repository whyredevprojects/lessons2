# CLAUDE.md — apps/demo

The runnable Flutter application that ties the whole monorepo together. This is
the only binary target in the repo; every other workspace package is a pure
Dart/Flutter library.

## Purpose

`apps/demo` constructs concrete implementations of the data sources and starts
the app. It deliberately does very little beyond wiring:

- Initialise `just_audio_background` so audio can keep playing in the
  background / lock screen.
- Open the local Hive boxes used by `LocalUserStateDataSource` (favorites and
  recents) via `LocalUserStateDataSource.init()`.
- Open the offline-download Hive boxes via `initOfflineHive()`.
- Build a Riverpod `ProviderScope` that overrides
  `contentDataSourceProvider` with `MockContentDataSource` and
  `userStateDataSourceProvider` with the initialised
  `LocalUserStateDataSource`.
- Render `DemoApp`, which pulls `appRouterProvider` and hands it to
  `MaterialApp.router`.

All pages, providers, and the router itself live in `packages/app_shell`.

## Files

- `lib/main.dart` — thin entry point; calls `bootstrapDemoApp()` with no arguments.
- `lib/bootstrap.dart` — `bootstrapDemoApp(...)` does all the wiring. Integration
  tests call this directly, passing `hivePath`, `skipJustAudioBackground: true`,
  and `extraOverrides` (typically fake audio ports) instead of `main()`.
- `lib/demo_app.dart` — the `DemoApp` widget (`MaterialApp.router` + theme).
- `pubspec.yaml` — depends on `data_models`, `data_mock`, `app_services`,
  `offline`, `app_shell`, plus `flutter_riverpod`, `just_audio_background`,
  and `audio_session`.
- `assets/sample_audio/` — synthetic sine tones that `MockContentDataSource`
  lecture URLs point at (`asset:///...`). Asset URLs play everywhere but
  can't be downloaded by the `offline` package.
- `android/`, `ios/`, `macos/`, `linux/`, `windows/`, `web/` — standard
  Flutter platform folders.

## Running

```sh
cd apps/demo
flutter run
```

Pick a device with `flutter devices` first; the app supports all Flutter
desktop and mobile targets plus web (with the expected offline-download
limitations on web — see `packages/offline/CLAUDE.md`).

## Where to make changes

- **Swap the mock backend for a real one.** Replace the
  `contentDataSourceProvider.overrideWithValue(MockContentDataSource())` line
  with your real implementation. Consider wrapping it in
  `CachingContentDataSource` from `app_services`.
- **Change the theme / top-level `MaterialApp` config.** Edit `DemoApp` in
  `lib/demo_app.dart`.
- **Add a new route or page.** Do **not** edit `apps/demo` — add the page and
  route to `packages/app_shell` instead. The demo only bootstraps.

## Do not

- Add business logic, providers, or pages here. Those belong in `app_shell`.
- Add widgets here. Those belong in `ui`.

## Keeping docs in sync

If you change what this entry point does (extra initialisation, different
overrides, new background services), update this file and the
`apps/demo/README.md` alongside the code. See the root `CLAUDE.md` for the
repo-wide policy.
