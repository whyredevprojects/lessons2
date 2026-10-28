# shaar_hayichud

Flutter app for the Shaar HaYichud audio classes. It reuses the workspace's
`app_shell` UI and plays recordings from the Shaar HaYichud CDN.

Class content (series, sections, lecture titles, durations, CDN folders) is
maintained in
[shaar-hayichud-sections](https://github.com/yringler/shaar-hayichud-sections)
and published as `https://www.shaarhayichudresources.com/data/v1/catalog.json`.
The app:

- ships a snapshot of that catalog in `assets/catalog.json`, so it works on
  first launch and offline;
- fetches the live catalog in the background on each launch and uses it from
  the next launch on;
- reads it through the `shaar_hayichud_data` Dart package from the same repo,
  pinned by git commit in `pubspec.yaml`.

To change class content, edit `data/classes.txt` in shaar-hayichud-sections.
To ship it inside the app, copy that repo's built `data/dist/v1/catalog.json`
over `assets/catalog.json`.

## Development

```sh
cd apps/shaar_hayichud
flutter run
flutter test
flutter build web --release --wasm
```
