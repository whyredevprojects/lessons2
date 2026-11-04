import 'package:app_core/app_core.dart';
import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:text_shell/text_shell.dart';

/// Saved favorites and recents (UserTarget) open through the lecture
/// library's paths, and the mini player opens chapter paths. Moving
/// the app from app_shell to this shell must keep every one of them routable.
class _UserState implements UserStateDataSource {
  _UserState(this.startDestination);
  final String startDestination;

  @override
  AppSettings get appSettings =>
      AppSettings(startDestination: startDestination);

  @override
  Stream<AppSettings> watchAppSettings() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

GoRouter _router(String start, {ReadingPlace? lastRead}) {
  final settings = MemoryTextSettingsStore();
  if (lastRead != null) settings.write(TextSettings(lastRead: lastRead));
  final c = ProviderContainer(
    overrides: [
      userStateDataSourceProvider.overrideWithValue(_UserState(start)),
      textSettingsStoreProvider.overrideWithValue(settings),
    ],
  );
  addTearDown(c.dispose);
  return c.read(textRouterProvider);
}

void main() {
  late GoRouter router;

  setUp(() => router = _router('home'));

  group('where the app opens', () {
    String start(String name, {ReadingPlace? lastRead}) => _router(
      name,
      lastRead: lastRead,
    ).routeInformationProvider.value.uri.toString();

    test('the text by default: the contents, or the last place read', () {
      expect(start('home'), TextRoutes.home);
      expect(start('unknown'), TextRoutes.home);
      expect(
        start('home', lastRead: const ReadingPlace('chapter_10', 'w1')),
        '/text/chapter_10?line=w1',
      );
      expect(
        start('text', lastRead: const ReadingPlace('chapter_10')),
        '/text/chapter_10',
      );
    });

    test('a start screen chosen with a long-press', () {
      const place = ReadingPlace('chapter_10', 'w1');
      expect(start('classes', lastRead: place), '/');
      expect(start('favorites', lastRead: place), '/favorites');
      expect(start('progress'), '/progress');
    });
  });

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
    expect(matched('/favorites'), '/favorites');
    expect(matched('/progress'), '/progress');
  });

  test('Downloads opens over the tabs; its old path still matches', () {
    expect(matched('/downloads'), '/downloads');
    expect(matched('/settings/downloads'), '/settings/downloads');
    expect(router.configuration.routes.first, isA<GoRoute>());
    expect((router.configuration.routes.first as GoRoute).path, '/downloads');
  });

  test('the text has its own paths', () {
    expect(matched(TextRoutes.home), TextRoutes.home);
    expect(
      matched(TextRoutes.chapter('chapter_10', lineId: 'wospio7l')),
      '/text/:chapterKey',
    );
  });

  test('chapter links carry the line', () {
    expect(TextRoutes.chapter('chapter_10'), '/text/chapter_10');
    expect(
      TextRoutes.chapter('chapter_10', lineId: 'a b'),
      '/text/chapter_10?line=a+b',
    );
  });
}
