# demo

The runnable Flutter demo app for the `lecture_app` workspace. It wires the
shared packages together with a mocked content backend so you can explore the
full UX without a real server.

## What it does

`lib/main.dart` is the only source file. It:

1. Initialises `just_audio_background` for lock-screen / background audio.
2. Opens the Hive boxes used for favorites / recents
   (`LocalUserStateDataSource.init()`).
3. Opens the Hive boxes used for lecture downloads (`initOfflineHive()`).
4. Starts a `ProviderScope` that overrides the content and user-state
   providers with concrete implementations (`MockContentDataSource`,
   `LocalUserStateDataSource`).
5. Renders `DemoApp`, which mounts the `GoRouter` exposed by
   `app_shell`'s `appRouterProvider`.

Everything else — pages, routing, widgets, business logic — lives in the
workspace packages under `../../packages`.

## Running

```sh
flutter run
```

From this directory, on any supported Flutter platform. Web is supported, but
lecture downloads are unavailable there (see `packages/offline`).

## Swapping in a real backend

Replace the `MockContentDataSource` override in `main.dart` with your real
`ContentDataSource` implementation. Consider wrapping it with
`CachingContentDataSource` from `app_services` and a persistent
`HiveCacheStorage` to cache remote responses across launches.
