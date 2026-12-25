import 'package:app_shell/app_shell.dart';
import 'package:data_models/data_models.dart';

/// What the Progress tab follows: the pages that the listener has finished
/// classes of. The core's default is everything on the home page, which here
/// is the whole archive several times over: far too much to count, and more
/// than anyone sets out to finish.
final archiveProgress = progressTrackedTagsProvider.overrideWith((ref) async {
  final source = ref.watch(contentDataSourceProvider);
  final pages = <String, NavigationTag>{};
  for (final id in await ref.watch(completedLectureIdsProvider.future)) {
    try {
      final parent = (await source.getLecture(id)).parentId;
      if (parent == null) continue;
      final page = await _pageOf(source, parent);
      if (page != null) pages[page.id] = page;
    } on ContentNotFoundException {
      // A class that a newer catalog no longer has.
    }
  }
  return pages.values.toList();
});

/// The page [parent], or the one that lists the series [parent].
Future<NavigationTag?> _pageOf(ContentDataSource source, String parent) async {
  try {
    return await source.getNavigationTag(parent);
  } on ContentNotFoundException {
    final page = (await source.getSeries(parent)).parentId;
    return page == null ? null : source.getNavigationTag(page);
  }
}
