# CLAUDE.md — packages/data_mock

A hard-coded `ContentDataSource` implementation used by the demo app and for
tests / development when a real backend isn't available.

## Responsibilities

- Provide a deterministic, in-memory set of navigation tags, meta tags,
  lectures, and one series.
- Implement every method of `ContentDataSource`:
  - `getHomeData()` — five top-level tiles: Torah, Philosophy, and Holidays
    (with images) plus Genesis and Shabbat (text-only, no imageUrl), plus a
    hero image URL.
  - `getChildren(UserTarget target)` — dispatches on target type: nav tags return
    children whose `parentId` matches the tag id, ordered by `displayOrder`;
    meta tags scan all lectures/series whose `metaTagIds` contains the id,
    sorted by title.
  - `resolveTags(List<UserTarget> targets)` — returns `NavigationCrumb`s for nav
    tag, meta tag, and series targets; wraps the result as `SubTagChild`,
    `MetaTagChild`, or `SeriesChild` respectively (throws `ArgumentError` on
    unknown ids or invalid target types).
  - `getLecture(id)` / `getSeries(id)` / `getNavigationTag(id)` /
    `getMetaTag(id)` — lookup by id, throws `ContentNotFoundException` on
    miss.
  - `getSeriesLectures(seriesId)` — resolves the series' `lectureRefs` to
    `Lecture` objects.

All data lives in `lib/src/mock_content_data_source.dart` as `static final`
maps on `MockContentDataSource`.

## Layout

```
lib/
├── data_mock.dart                    re-exports MockContentDataSource
└── src/
    └── mock_content_data_source.dart the single implementation file
```

## Content graph

```
torah          (top-level nav)
├── genesis     (sub-tag) → lec1, lec2, lec3
└── exodus      (sub-tag) → lec4, lec5, lec6, series1 (The Ten Commandments)
philosophy     (top-level nav) → lec7 (also under shabbat), lec10
holidays       (top-level nav)
├── shabbat    → lec7, lec8
└── passover   → lec9
Rabbi Cohen    (top-level meta: speaker_cohen) → lec1, lec2, lec4, lec5, lec8, lec10, series1
```

Extra items (behind "More"), one of each kind: the top-level tag `archive`
(its home tile is last and marked too) → lec12; the sub-tag
`genesis_drafts` under torah → lec13; the series
`series_philosophy_unedited` under philosophy → lec14; and lec11, the last
lecture of series1. A lecture whose `parentId` is a series is listed only
by that series.

MetaTag `speaker_cohen` is wired onto lectures via `metaTagIds` and exposed as a
top-level tile so the `MetaTagPage` feature is exercisable in the demo.

Lecture audio URLs are `asset:///assets/sample_audio/...` synthetic sine tones
that the host app bundles (`apps/demo/assets/sample_audio/`), so the demo plays
sound offline. Keep mock data clearly fake: real catalog content lives in
shaar-hayichud-sections and is consumed only by `apps/shaar_hayichud`. The Genesis lecture references a
public dummy PDF as its sole resource.

## Usage

```dart
import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';

final ContentDataSource source = MockContentDataSource();
final home = await source.getHomeData();
final lectures = await source.getSeriesLectures('series1');
```

The demo app wires this up via a Riverpod override — see
`apps/demo/lib/main.dart` and
`packages/app_core/lib/src/providers/infrastructure_providers.dart`.

## Adding content

Edit the `_navTags`, `_metaTags`, `_lectures`, and `_series` maps in
`mock_content_data_source.dart`. To add a lecture under an existing tag,
add an entry to `_lectures` with `parentId: '<tagId>'` and
`displayOrder: N`.

## Do not

- Add real HTTP, filesystem, or persistence here. This package is intentionally
  synchronous/in-memory. Real backends belong elsewhere.

## Keeping docs in sync

Update this file whenever the mock dataset changes shape (new content types,
new top-level tiles, altered parent/child structure). The root `CLAUDE.md`
explains the repo-wide policy.
