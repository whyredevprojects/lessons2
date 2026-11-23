# CLAUDE.md — packages/feature_flags

The one place build-time flags (`--dart-define`) are read: the release
channel, the study beta's closed-beta gate and the site a preview reads
the beta's guides from (`studyDataBase`). Pure Dart, no dependencies,
so any package can use it.

## The rule it keeps

Every build has the study guide, with the public edition of the series
whose teacher allowed publication. The other series may ship only to the
closed beta until their teacher gives permission. `studyBetaEnabled` (which
switches the app to the unlisted export of every series) is true only when
the build asked for it **and** it is a `closed-beta` build, a `preview`
build (the branch previews, unlisted, for the owner's review) or a
debug/profile run on a developer's machine, so a production (web or store)
or local release build leaves it out even if someone passes
`STUDY_BETA=true`. How a closed beta is cut, and every layer of the gate:
"Closed beta" in [apps/shaar_hayichud/README.md](../../apps/shaar_hayichud/README.md).

## Invariants

- **Read flags here only.** Never call `String/bool.fromEnvironment` for
  `STUDY_BETA`, `RELEASE_CHANNEL` or `STUDY_DATA_BASE` anywhere else; `tool/ci/check_gate.sh`
  fails a PR that does. Only `tool/ci/flutter_build.sh` passes them.
- **Constants, used as constants.** Guard beta-only code with
  `if (studyBetaEnabled)` (or a `const` conditional) so the compiler drops
  it from every other build. Copying the flag into a runtime value (a
  provider, a setting, a variable that isn't `const`) would keep the code in
  every build.
- **The marker.** `studyBetaBuildMarker` must be reached only from code
  behind the flag; CI searches built artifacts for it
  (`tool/ci/verify_gate.sh`) and `tool/ci/probe_gate.sh` compiles
  `tool/probe.dart` with every flag combination. If it is renamed, update
  both scripts. `verify_gate.sh` also looks for the beta export's folder
  name (see the study guide package's CLAUDE.md), so a use of it outside
  the flag fails too.
- **No assets.** Assets are bundled whatever the code does, so the study
  guides come from the network, never from a `flutter: assets:` entry.

## Running the beta locally

`flutter run --dart-define=STUDY_BETA=true` (channel `dev`, debug). A local
`flutter build --release` never has it: release builds come from CI.
