import 'dart:async';

import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:app_shell/src/widgets/share_class.dart';
import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'support/shell_harness.dart';

/// Sharing a class, and opening a link to one.

class _Links extends ClassLinks {
  const _Links();

  @override
  Uri of(String lectureId, AppLocalizations words) =>
      Uri.parse('https://site.example/${words.localeName}/$lectureId');

  @override
  String credit(AppLocalizations words) => 'Rabbi Somebody';

  @override
  LinkedClass? read(Uri link) => link.host != 'site.example'
      ? null
      : LinkedClass(
          UserTarget.lecture(link.pathSegments.last),
          at: switch (int.tryParse(link.fragment)) {
            final s? => Duration(seconds: s),
            _ => null,
          },
        );
}

void main() {
  late FakeAudioPlayerPort player;
  late StreamController<Uri> links;
  late ProviderContainer container;
  late GoRouter router;

  Future<void> pump(
    WidgetTester tester, {
    ClassLinks? classLinks = const _Links(),
    Uri? opening,
  }) async {
    phoneView(tester, width: 430);
    player = FakeAudioPlayerPort();
    links = StreamController<Uri>.broadcast();
    addTearDown(links.close);
    final downloads = FakeDownloadService();
    container = ProviderContainer(
      retry: appRetry,
      overrides: [
        contentDataSourceProvider.overrideWithValue(MockContentDataSource()),
        userStateDataSourceProvider.overrideWithValue(
          FakeUserStateDataSource(),
        ),
        audioPlayerPortProvider.overrideWithValue(player),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        downloadServiceProvider.overrideWithValue(downloads),
        allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
        openedLinksProvider.overrideWithValue(links.stream),
        libraryConfigProvider.overrideWithValue(
          LibraryConfig(classLinks: classLinks),
        ),
      ],
    );
    addTearDown(container.dispose);
    router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: ClassLinkHost(
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: interfaceDelegates,
            supportedLocales: const [Locale('en'), Locale('he')],
          ),
        ),
      ),
    );
    if (opening != null) links.add(opening);
    await settle(tester);
  }

  Future<void> open(WidgetTester tester, String link) async {
    links.add(Uri.parse(link));
    await settle(tester);
  }

  String path() => router.state.uri.toString();

  test('what is sent has no invisible marks, and the link by itself', () {
    final text = sharedText(
      const Lecture(
        id: '7',
        title: '\u2067תניא פרק א\u2069',
        subtitle: '\u2068Reb A\u2069 · \u2068Yiddish\u2069',
        durationSeconds: 60,
      ),
      const _Links(),
      englishWords,
    );
    expect(
      text,
      'תניא פרק א\nReb A · Yiddish\nRabbi Somebody\nhttps://site.example/en/7',
    );
  });

  testWidgets('Share is on the class page of an app that has links', (
    tester,
  ) async {
    await pump(tester);
    router.go(LibraryPaths.lecture('lec1'));
    await settle(tester);
    expect(find.text('Share'), findsOneWidget);
  });

  testWidgets('and on no other', (tester) async {
    await pump(tester, classLinks: null);
    router.go(LibraryPaths.lecture('lec1'));
    await settle(tester);
    expect(find.text('Share'), findsNothing);
  });

  testWidgets('where nothing can share, the text is copied', (tester) async {
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/share'),
      (_) => throw PlatformException(code: 'none'),
    );
    addTearDown(() {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      messenger.setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/share'),
        null,
      );
    });
    await pump(tester);
    router.go(LibraryPaths.lecture('lec1'));
    await settle(tester);
    await tester.tap(find.text('Share'));
    await settle(tester);
    expect(copied, endsWith('\nhttps://site.example/en/lec1'));
    expect(find.text(englishWords.linkCopied), findsOneWidget);
  });

  testWidgets('a link that starts the app: its class, over the home page', (
    tester,
  ) async {
    await pump(tester, opening: Uri.parse('https://site.example/en/lec1'));
    expect(path(), '/lecture/lec1');
    expect(player.setSourceCalls, isEmpty);
    router.pop();
    await settle(tester);
    expect(path(), '/');
  });

  testWidgets('a link opens over the page showing, and Back returns to it', (
    tester,
  ) async {
    await pump(tester);
    router.go(LibraryPaths.lecture('lec1'));
    await settle(tester);
    await open(tester, 'https://site.example/en/lec2');
    expect(path(), '/lecture/lec2');
    router.pop();
    await settle(tester);
    expect(path(), '/lecture/lec1');
  });

  testWidgets('from another tab, or from Settings, it is a jump', (
    tester,
  ) async {
    await pump(tester);
    for (final from in ['/favorites', settingsPath]) {
      from == settingsPath ? unawaited(router.push(from)) : router.go(from);
      await settle(tester);
      await open(tester, 'https://site.example/en/lec2');
      expect(path(), '/lecture/lec2', reason: from);
      expect(find.text('Share'), findsOneWidget);
      router.pop();
      await settle(tester);
      expect(path(), '/', reason: from);
    }
  });

  testWidgets('a time is offered, and played only on a tap', (tester) async {
    await pump(tester);
    await open(tester, 'https://site.example/en/lec1#75');
    expect(player.setSourceCalls, isEmpty);
    // Another time in the class that is showing.
    await open(tester, 'https://site.example/en/lec1#90');
    expect(find.text('Play from 1:15'), findsNothing);
    await tester.tap(find.text('Play from 1:30'));
    await settle(tester);
    expect(container.read(playbackProvider).currentLecture?.id, 'lec1');
    expect(find.textContaining('Play from'), findsNothing);
    router.pop();
    await settle(tester);
    expect(path(), '/');
  });

  testWidgets('links that are not of classes are left alone', (tester) async {
    await pump(tester);
    await open(tester, 'https://accounts.example/app/x/sign-in#e=a&c=1');
    expect(path(), '/');
  });

  testWidgets('a class that is not here is on the website', (tester) async {
    await pump(tester);
    await open(tester, 'https://site.example/en/new-one');
    expect(find.text(englishWords.classNotHere), findsOneWidget);
    expect(find.text(englishWords.openOnWebsite), findsOneWidget);
  });
}
