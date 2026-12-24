# data_models

Shared immutable models and the `ContentDataSource` interface used by the rest
of the workspace. Plain Dart — no Flutter, no Hive, no Riverpod.

## What's inside

Content types:

- `Lecture`, `Series`, `NavigationTag`, `MetaTag`
- `MediaRepresentation`, `Resource`, `ParentRef`
- `NavigationChild` (sealed: `SubTagChild` | `LectureChild` | `SeriesChild`)
- `NavigationCrumb`, `HomeData`, `ContentArea`, `TopLevelItem`, `TopLevelTarget`

User-state types (used by favorites / recents / resume positions):

- `UserTarget` — sealed union of `lecture` / `series` / `navigationTag` /
  `metaTag`, with `key` / `parseKey` helpers for stable string IDs.
- `FavoriteItem`, `RecentItem`
- `PlaybackPositionItem` — per-lecture resume position
  (`lectureId`, `position`, optional `duration`, `updatedAt`).

Interfaces:

- `ContentDataSource` — `getHomeData`, `getChildren`, `resolveTags`,
  `getLecture`, `getSeries`, `getSeriesLectures`. Implemented by
  [`data_mock`](../data_mock) and decorated by
  [`app_services`](../app_services).

## Usage

```dart
import 'package:data_models/data_models.dart';

final target = UserTarget.lecture('lec1');
print(target.key); // 'lecture:lec1'

final decoded = UserTarget.parseKey('series:s42');
// decoded is SeriesUserTarget(id: 's42')
```

## Code generation

Types use Freezed + `json_serializable`. After editing any annotated source,
run the workspace build_runner:

```sh
melos run build_runner
```

## Dependency policy

This package must remain free of Flutter, Hive, Riverpod, and HTTP
dependencies. It is a vocabulary package, not a behaviour package.
