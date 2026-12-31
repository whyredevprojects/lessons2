# CLAUDE.md — packages/app_data

Downloads an app's data, keeps it, and brings it up to date (README). It knows nothing of what is in the files or of any app: `DataSource` says where they are, how the manifest reads, which files the app opens with, and how to try them.

## Invariants

- **The files of two builds are never mixed.** A running app stays with the build it opened with; a newer one waits for the next start.
- **A build is only used once the app's own parser has read it**, and only what is whole is kept: each file is checked against its hash and gets its name when all of it is written, and a manifest is written after its files.
- **What works is never given up for what might**: a newer build that is broken, half here or gone changes nothing for the listener, and nothing is shown about it.
- **The listener's own things are not here.** Goals, favorites, places and downloaded classes are in other packages' boxes and folders; nothing here opens or deletes those.
- **An app that uses this keeps the folder `app_data` out of the device's backup**, on Android and on iOS (`data_store_io.dart` says why, `apps/chassidus_archive` and `apps/emunas` how).
- **It tries again by itself**, at a growing distance, and at once when a connection comes back. Only a change counts, since a device may tell its state to every new listener.
