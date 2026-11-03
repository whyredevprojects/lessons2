import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:text_shell/text_shell.dart';

/// Saved favorites and recents (UserTarget) open through the lecture
/// library's paths, and the mini player / search open chapter paths. Moving
/// the app from app_shell to this shell must keep every one of them routable.
void main() {
  late ProviderContainer container;
  late GoRouter router;

  setUp(() {
    container = ProviderContainer();
    router = container.read(textRouterProvider);
  });

  tearDown(() => container.dispose());

  String? matched(String location) {
    final match = router.configuration.findMatch(Uri.parse(location));
    if (match.isError || match.matches.isEmpty) return null;
    return match.fullPath;
  }

  test('the lecture library keeps its paths (saved favorites and recents)', () {
    expect(matched('/'), '/');
    expect(matched('/lecture/001 Intro.mp3'), '/lecture/:lectureId');
    expect(matched('/series/12'), '/series/:seriesId');
    expect(matched('/nav/3'), '/nav/:tagId');
    expect(matched('/meta/7'), '/meta/:metaId');
    expect(matched('/recents'), '/recents');
    expect(matched('/settings/downloads'), '/settings/downloads');
    expect(matched('/favorites'), '/favorites');
    expect(matched('/progress'), '/progress');
  });

  test('the text has its own paths', () {
    expect(router.routeInformationProvider.value.uri.path, TextRoutes.home);
    expect(matched(TextRoutes.home), TextRoutes.home);
    expect(
      matched(TextRoutes.chapter('chapter_10', lineId: 'wospio7l')),
      '/text/:chapterKey',
    );
    expect(matched('${TextRoutes.search}?q=x'), TextRoutes.search);
  });

  test('chapter links carry the line', () {
    expect(TextRoutes.chapter('chapter_10'), '/text/chapter_10');
    expect(
      TextRoutes.chapter('chapter_10', lineId: 'a b'),
      '/text/chapter_10?line=a+b',
    );
  });
}
