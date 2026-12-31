import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:account/account.dart';
import 'package:account/src/account_notifier.dart';
import 'package:account/src/device_passkeys.dart';
import 'package:account/src/sign_in_links.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:data_mock/data_mock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:goals/goals.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import 'support/fakes.dart';

/// Signing in and out by taps, on the real lecture shell.

class _App {
  _App(this.tester, this.device, this.passkeys);

  final WidgetTester tester;
  final Device device;

  /// Null for a device with none, as the test's own is.
  final FakePasskeys? passkeys;

  /// The links that open the app.
  final links = StreamController<Uri>();
  late final ProviderContainer container;
  late final GoRouter router;

  Future<void> pump() async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final downloads = FakeDownloadService();
    container = ProviderContainer(
      retry: appRetry,
      overrides: [
        contentDataSourceProvider.overrideWithValue(MockContentDataSource()),
        userStateDataSourceProvider.overrideWithValue(device.user),
        audioPlayerPortProvider.overrideWithValue(FakeAudioPlayerPort()),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        downloadServiceProvider.overrideWithValue(downloads),
        allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
        downloadSettingsRepositoryProvider.overrideWithValue(
          FakeDownloadSettingsRepository(),
        ),
        languageFilterStoreProvider.overrideWithValue(device.languages),
        libraryConfigProvider.overrideWithValue(
          LibraryConfig(
            tabs: [goalsTab()],
            menuItems: const [AccountMenuItem()],
            settingsItems: const [AccountSettingsItem()],
            fullPages: accountPages(),
          ),
        ),
        ...goalsOverrides(store: device.goals, note: accountGoalsNote),
        ...accountOverrides(
          store: device.account,
          api: device.servers.api(),
          name: 'Emunas',
        ),
        openedLinksProvider.overrideWithValue(links.stream),
        if (passkeys case final passkeys?)
          devicePasskeysProvider.overrideWithValue(passkeys),
      ],
    );
    router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: AccountHost(
          router: appRouterProvider,
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: interfaceDelegates,
            supportedLocales: const [Locale('en'), Locale('he')],
          ),
        ),
      ),
    );
    await settle();
  }

  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle();
  }

  Future<void> signIn(String email) async {
    await tester.enterText(find.byKey(TestKeys.accountEmail), email);
    await tap(find.text(words.accountSendCode));
    await tester.enterText(find.byKey(TestKeys.accountCode), FakeServers.code);
    await settle();
  }

  static Uri link(
    String email, {
    String code = FakeServers.code,
    String app = 'emunas',
  }) => Uri.parse(
    'https://accounts.torahlearningtools.com/app/$app/sign-in'
    '#e=${Uri.encodeQueryComponent(email)}&c=$code',
  );

  Future<void> open(Uri link) async {
    links.add(link);
    await settle();
  }

  String get location => router.state.uri.path;
  List<String> get goals => [
    for (final g in container.read(goalsProvider)) g.name,
  ];
  Future<void> close() async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await Device.closeAll();
  }
}

final words = englishWords;

void main() {
  late FakeServers servers;
  late Directory folder;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('account_app');
    servers = FakeServers();
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<_App> start(
    WidgetTester tester, [
    Future<void> Function(Device)? before,
    FakePasskeys? passkeys,
    String? link,
  ]) async {
    final device = Device(servers, folder);
    await device.open(inMemory: true);
    await before?.call(device);
    final app = _App(tester, device, passkeys);
    if (link != null) app.links.add(_App.link(link));
    await app.pump();
    return app;
  }

  testWidgets('from the menu: a wrong code, the right one, and out again', (
    tester,
  ) async {
    final app = await start(tester);
    await app.tap(find.byKey(TestKeys.menuButton));
    await app.tap(find.byKey(TestKeys.menuAccount));
    expect(app.location, '/account');

    await tester.enterText(find.byKey(TestKeys.accountEmail), 'nobody');
    await app.tap(find.text(words.accountSendCode));
    expect(find.text(words.accountEmailInvalid), findsOneWidget);
    await tester.enterText(find.byKey(TestKeys.accountEmail), 'a@gmial.com');
    await app.tap(find.text(words.accountSendCode));
    expect(servers.asked, isEmpty);
    await app.tap(find.textContaining('a@gmail.com'));
    // Only filled in, to be looked at.
    expect(servers.asked, isEmpty);
    await app.tap(find.text(words.accountSendCode));
    expect(find.text(words.accountCheckEmail), findsOneWidget);

    await tester.enterText(find.byKey(TestKeys.accountCode), 'no 00-00 00');
    await app.settle();
    expect(find.text(words.accountCodeWrong(4)), findsOneWidget);
    await tester.enterText(find.byKey(TestKeys.accountCode), FakeServers.code);
    await app.settle();
    expect(app.location, '/account');
    expect(find.text(words.accountSignOut), findsOneWidget);
    expect(find.text(words.accountSynced(words.justNow)), findsOneWidget);
    expect(
      app.container.read(accountTokenProvider),
      servers.sessions.keys.single,
    );

    await app.tap(find.text(words.accountSignOut));
    await app.tap(find.text(words.accountSignOut).last);
    expect(app.location, '/');
    expect(app.container.read(accountProvider).session, isNull);
    expect(servers.sessions, isEmpty);
    expect(app.container.read(accountTokenProvider), isNull);
    await app.close();
  });

  testWidgets('the link in the email, tapped while its code is waited for', (
    tester,
  ) async {
    final app = await start(tester, (d) => d.goals.save(goalOf('Mine')));
    await app.tap(find.byKey(TestKeys.navGoals));
    await app.tap(find.text(words.accountSignIn).last);
    await tester.enterText(find.byKey(TestKeys.accountEmail), 'A+b@x.com');
    await app.tap(find.text(words.accountSendCode));
    // Another app's, and one that is no link of ours.
    await app.open(_App.link('a+b@x.com', app: 'archive'));
    app.links.add(Uri.parse('https://accounts.torahlearningtools.com/%'));
    await app.settle();
    expect(find.text(words.accountCheckEmail), findsOneWidget);
    // An older email's: back to the code.
    await app.open(_App.link('a+b@x.com', code: '000000'));
    expect(find.text(words.accountLinkDead), findsOneWidget);
    expect(find.byKey(TestKeys.accountCode), findsOneWidget);
    servers.online = false;
    await app.open(_App.link('a+b@x.com'));
    expect(find.text(words.accountOffline), findsOneWidget);
    servers.online = true;
    await app.tap(find.text(words.accountSignIn).last);
    expect(app.container.read(accountProvider).session?.email, 'a+b@x.com');
    expect(find.text(words.accountAddQuestion), findsOneWidget);
    await app.tap(find.text(words.accountAdd));
    expect(app.location, '/goals');
    // Tapped again: it is done.
    await app.open(_App.link('a+b@x.com'));
    expect(app.location, '/account');
    expect(servers.sessions, hasLength(1));
    await app.close();
  });

  testWidgets('the link starts the app that was closed for the email', (
    tester,
  ) async {
    final app = await start(
      tester,
      (d) async {
        await d.account.setAskedCode('a@x.com');
      },
      null,
      'a@x.com',
    );
    expect(app.container.read(accountProvider).session?.email, 'a@x.com');
    expect(app.location, '/account');
    expect(find.text(words.accountSignOut), findsOneWidget);
    await app.close();
  });

  testWidgets('Android starting the app again with a link that is used', (
    tester,
  ) async {
    final app = await start(
      tester,
      (d) async {
        await d.signIn('a@x.com');
        await d.account.addUsedLink('b@x.com ${FakeServers.code}');
      },
      null,
      'b@x.com',
    );
    expect(app.location, '/');
    // Now it is tapped.
    await app.open(_App.link('b@x.com'));
    expect(find.text(words.accountLinkQuestion), findsOneWidget);
    await app.tap(find.text(words.cancel));
    expect(app.location, '/');
    await app.close();
  });

  testWidgets("a link that wasn't asked for here asks first", (tester) async {
    final app = await start(tester);
    await app.open(_App.link('other@x.com'));
    expect(find.text(words.accountLinkQuestion), findsOneWidget);
    expect(find.textContaining('other@x.com'), findsOneWidget);
    expect(servers.asked, isEmpty);
    await app.tap(find.text(words.cancel));
    expect(app.container.read(accountProvider).session, isNull);
    await app.signIn('a@x.com');
    expect(app.location, '/');
    await app.device.goals.save(goalOf('Late'));

    await app.open(_App.link('other@x.com'));
    expect(find.text(words.accountLinkSwitch), findsOneWidget);
    await app.open(_App.link('other@x.com', code: '000000'));
    await app.tap(find.text(words.accountSignIn).last);
    // Nobody is signed out for a link that doesn't do.
    expect(app.container.read(accountProvider).session?.email, 'a@x.com');
    expect(find.text(words.accountLinkDead), findsOneWidget);
    await app.tap(find.text(words.close));
    expect(app.location, '/');
    await app.open(_App.link('other@x.com'));
    await app.tap(find.text(words.accountSignIn).last);
    expect(app.container.read(accountProvider).session?.email, 'other@x.com');
    expect(app.location, '/');
    expect(app.goals, isEmpty);
    expect(servers.itemsOf('a@x.com').keys, contains(('goal', 'Late')));
    expect(servers.sessions.values, ['other@x.com']);
    await app.close();
  });

  testWidgets('a passkey: added after a code, then used, then unknown', (
    tester,
  ) async {
    final phone = FakePasskeys();
    final app = await start(tester, null, phone);
    app.router.go('/account');
    await app.settle();
    await app.tap(find.byKey(TestKeys.accountPasskey));
    expect(find.text(words.accountPasskeyNone), findsOneWidget);
    await app.signIn('a@x.com');

    // Signed in a while ago: who is it?
    servers.fresh = false;
    await app.tap(find.byKey(TestKeys.accountPasskey));
    await app.tap(find.text(words.accountContinue));
    expect(find.text(words.accountCheckEmail), findsOneWidget);
    phone.willing = false;
    await tester.enterText(find.byKey(TestKeys.accountCode), FakeServers.code);
    await app.settle();
    // Not wanted after all: still here, with nothing said to be wrong.
    expect(servers.passkeys, isEmpty);
    expect(app.location, '/account/passkey');
    phone.willing = true;
    await app.tap(find.text(words.accountContinue));
    expect(servers.passkeys, {'passkey': 'a@x.com'});
    expect(app.location, '/account');
    expect(find.text(words.accountPasskeyAdded), findsOneWidget);
    expect(find.text(words.remove), findsOneWidget);
    // The confirmed session is instead of the one before.
    expect(servers.sessions, hasLength(1));

    await app.container.read(accountProvider.notifier).signOut();
    app.router.go('/account/sign-in');
    await app.settle();
    phone.willing = false;
    await app.tap(find.byKey(TestKeys.accountPasskey));
    expect(app.container.read(accountProvider).session, isNull);
    servers.passkeys.clear();
    phone.willing = true;
    await app.tap(find.byKey(TestKeys.accountPasskey));
    expect(find.text(words.accountPasskeyNone), findsOneWidget);
    expect(phone.forgotten, ['passkey']);
    servers.passkeys['passkey'] = 'a@x.com';
    await app.tap(find.byKey(TestKeys.accountPasskey));
    expect(app.container.read(accountProvider).session?.email, 'a@x.com');
    expect(app.location, '/account');
    await app.close();
  });

  testWidgets('a passkey refused once it was made is not left on the phone', (
    tester,
  ) async {
    final phone = FakePasskeys();
    final app = await start(tester, null, phone);
    app.router.go('/account');
    await app.settle();
    await app.signIn('a@x.com');
    await app.tap(find.byKey(TestKeys.accountPasskey));
    phone.meanwhile = () => servers.fresh = false;
    await app.tap(find.text(words.accountContinue));
    expect(phone.forgotten, ['passkey']);
    phone.meanwhile = null;
    await tester.enterText(find.byKey(TestKeys.accountCode), FakeServers.code);
    await app.settle();
    expect(servers.passkeys, {'passkey': 'a@x.com'});
    await app.close();
  });

  testWidgets('no word of passkeys where there are none', (tester) async {
    final app = await start(tester);
    app.router.go('/account');
    await app.settle();
    expect(find.byKey(TestKeys.accountPasskey), findsNothing);
    await app.signIn('a@x.com');
    expect(find.byKey(TestKeys.accountPasskey), findsNothing);
    await app.close();
  });

  testWidgets('from the goals: asks about those here, and goes back', (
    tester,
  ) async {
    final app = await start(tester, (d) => d.goals.save(goalOf('Mine')));
    await app.tap(find.byKey(TestKeys.navGoals));
    await app.tap(find.text(words.accountSignIn).last);
    await app.signIn('a@x.com');
    expect(find.text(words.accountAddQuestion), findsOneWidget);
    expect(app.goals, isEmpty);
    await app.tap(find.text(words.accountAdd));
    expect(app.location, '/goals');
    expect(app.goals, ['Mine']);
    expect(find.text(words.accountGoalsLine), findsNothing);
    expect(servers.itemsOf('a@x.com').keys, contains(('goal', 'Mine')));

    // Changed on another device meanwhile.
    await servers.api().sync(
      servers.sessions.keys.single,
      since: 0,
      items: [app.device.data.all().first.withoutValue()],
    );
    unawaited(app.container.read(accountProvider.notifier).sync());
    await app.settle();
    expect(app.goals, isEmpty);
    await app.close();
  });

  testWidgets('the line under the goals can be sent away for good', (
    tester,
  ) async {
    final app = await start(tester, (d) => d.goals.save(goalOf('Mine')));
    await app.tap(find.byKey(TestKeys.navGoals));
    await app.tap(find.byTooltip(words.accountGoalsLineDismiss));
    expect(find.text(words.accountGoalsLine), findsNothing);
    expect(app.device.account.goalsNoteOff, isTrue);
    await app.close();
  });

  testWidgets('deleting the account can leave what is here', (tester) async {
    final app = await start(tester);
    app.router.go('/account');
    await app.settle();
    await app.signIn('a@x.com');
    await app.device.goals.save(goalOf('Kept'));
    // On its own address, as a browser opens it: nothing is under it.
    app.router.go('/account/delete');
    await app.settle();
    await app.tap(find.text(words.accountDeleteSendCode));
    expect(servers.asked, isNot(contains('/api/delete/code')));
    await app.tap(find.text(words.accountContinue));
    await tester.enterText(find.byKey(TestKeys.accountCode), FakeServers.code);
    await app.settle();
    expect(servers.accounts, isEmpty);
    expect(app.location, '/');
    expect(find.byKey(TestKeys.menuButton), findsOneWidget);
    expect(app.goals, ['Kept']);
    await app.close();
  });

  testWidgets('back at the code after the app was closed for the email', (
    tester,
  ) async {
    final app = await start(tester, (d) => d.account.setAskedCode('a@x.com'));
    expect(find.text(words.accountCheckEmail), findsOneWidget);
    expect(find.textContaining('a@x.com'), findsOneWidget);
    // Not again at the next start.
    expect(app.device.account.askedCode?.email, 'a@x.com');
    expect(app.device.account.takeReopening(), isFalse);
    await app.close();
  });

  testWidgets('the player stops for a sign-out, and its place leaves with the '
      'account', (tester) async {
    final app = await start(tester);
    // The test font is wide for the recents' heading.
    tester.view.physicalSize = const Size(800, 844);
    final player = app.container.read(playbackProvider.notifier);
    app.router.go('/account');
    await app.settle();
    final lecture = await tester.runAsync(
      () async => (await MockContentDataSource().getLecture('lec1')),
    );
    unawaited(player.load(lecture!));
    await app.settle();
    // What plays as someone signs in goes on.
    await app.signIn('a@x.com');
    expect(app.container.read(playbackProvider).currentLecture, isNotNull);
    final own = jsonEncode(app.device.account.aside);
    await app.tap(find.text(words.accountNotNow));
    await app.tap(find.text(words.accountSignOut));
    await app.tap(find.text(words.accountSignOut).last);
    expect(app.container.read(playbackProvider).currentLecture, isNull);
    // As the device had it, with nothing of what was played since.
    expect(jsonEncode(app.device.data.all()), own);
    await app.close();
  });

  testWidgets('a server that hangs holds up no sign-out', (tester) async {
    final app = await start(tester);
    app.router.go('/account');
    await app.settle();
    await app.signIn('a@x.com');
    servers.meanwhile = () => Completer<void>().future;
    unawaited(app.device.goals.save(goalOf('Late')));
    await app.tap(find.text(words.accountSignOut));
    await app.tap(find.text(words.accountSignOut).last);
    expect(find.text(words.accountSigningOut), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await app.settle();
    expect(app.container.read(accountProvider).session, isNull);
    expect(app.goals, isEmpty);
    // The request itself, given up on.
    await tester.pump(const Duration(seconds: 30));
    await app.close();
  });
}
