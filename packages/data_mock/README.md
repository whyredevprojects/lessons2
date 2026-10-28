# data_mock

An in-memory `ContentDataSource` implementation with a handful of hard-coded
lectures, a series, and a small navigation-tag hierarchy. Used by the demo app
and for development / testing when no real backend is available.

## Usage

```dart
import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';

final ContentDataSource source = MockContentDataSource();
final home = await source.getHomeData();
```

Drop it into a Riverpod `ProviderScope` override in place of a real
`ContentDataSource` (see `apps/demo/lib/main.dart`):

```dart
ProviderScope(
  overrides: [
    contentDataSourceProvider.overrideWithValue(MockContentDataSource()),
  ],
  child: ...,
)
```

## What's included

- Three top-level navigation tiles: **Torah Study**, **Jewish Philosophy**,
  **Holidays & Shabbat**.
- Sub-tags beneath them (Genesis, Exodus, Shabbat, Passover).
- Ten lectures with sample audio (synthetic tones bundled by `apps/demo`), one series ("The Ten Commandments") that
  groups three of them.

Edit `lib/src/mock_content_data_source.dart` to change the dataset.

## Dependencies

Only `data_models`. No Flutter, no persistence, no network.
