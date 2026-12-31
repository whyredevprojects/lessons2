# class_search

The search page of an app on `app_shell`. It finds pages (speakers, sefarim,
series) and classes by their names, on the device and as you type, and places
inside the classes by meaning, from a server. Tapping a place opens the class
and plays it from there.

```dart
libraryConfigProvider.overrideWithValue(
  LibraryConfig(
    appBarActions: const [SearchButton()],
    pages: [classSearchRoute()],
  ),
),
classSearchSourceProvider.overrideWith((ref) => ...), // the app's own
```

With `classAnswersProvider` too, "Answer with AI" stands above the results: an
answer written from the classes, each claim with a number that plays its
source, for someone signed in. They can share one: it gets a page on the
archive's site, for whoever has the link. Without it the page is a search alone.

`MeaningSearch` and `MeaningAnswers` ask the server the Chassidus archive runs (`sites/apps/search`
in the chassidus-archive repository). An app with a server of its own reads it itself,
as Emunas does.
