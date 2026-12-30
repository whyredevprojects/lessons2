import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:account/src/account_api.dart';
import 'package:account/src/email_address.dart';
import 'package:app_services/app_services.dart' show noteLostBox;
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goals/goals.dart';
import 'package:hive_ce/hive_ce.dart';

import 'support/fakes.dart';

/// What is saved, between devices and people.

const _one = UserTarget.lecture('c1');
const _two = UserTarget.lecture('c2');

void main() {
  late FakeServers servers;
  late Device phone;
  late Device tablet;
  late Directory folder;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('account');
    servers = FakeServers();
    phone = Device(servers, await Directory('${folder.path}/p').create());
    tablet = Device(servers, await Directory('${folder.path}/t').create());
    await phone.open();
  });
  tearDown(() async {
    await Device.closeAll();
    await folder.delete(recursive: true);
  });

  List<String> names(Device d) => [for (final g in d.goals.read()) g.name];

  test('with nobody signed in, nothing is sent', () async {
    await phone.goals.save(goalOf('g'));
    await phone.sync();
    expect(servers.asked, isEmpty);
    expect(phone.account.hasUnsent, isFalse);
  });

  test('all kinds reach another device, and deletions too', () async {
    await phone.signIn('a@x.com');
    await phone.goals.save(goalOf('g', usedAt: DateTime(2026, 12, 3)));
    await phone.marks.write('ch1', DateTime(2026, 12, 2));
    await phone.user.addFavorite(_one, 'One');
    await phone.user.recordRecent(_two, 'Two');
    await phone.user.markCompleted('c1', durationSeconds: 60);
    await phone.user.savePlaybackPosition(
      'c2',
      const Duration(seconds: 30),
      duration: const Duration(minutes: 5),
    );
    await phone.languages.write(['yi']);
    await phone.sync();
    expect(phone.account.hasUnsent, isFalse);

    await tablet.open();
    await tablet.signIn('a@x.com');
    await tablet.sync();
    expect(names(tablet), ['g']);
    expect(tablet.goals.read().single.usedAt, DateTime(2026, 12, 3));
    expect(tablet.marks.read(), {'ch1': DateTime(2026, 12, 2)});
    expect(tablet.user.allFavorites.single.title, 'One');
    expect(tablet.user.allRecents.single.title, 'Two');
    expect(tablet.user.allCompletions.single.durationSeconds, 60);
    expect(
      (await tablet.user.getPlaybackPosition('c2'))?.position,
      const Duration(seconds: 30),
    );
    expect(tablet.languages.read(), ['yi']);

    await tablet.goals.delete('g');
    await tablet.marks.write('ch1', null);
    await tablet.user.removeFavorite(_one);
    await tablet.user.markUncompleted('c1');
    await tablet.user.clearPlaybackPosition('c2');
    await tablet.sync();

    await phone.open();
    await phone.sync();
    expect(phone.data.all().map((i) => i.kind), ['recent']);
    // Settled: nothing goes back and forth.
    final before = servers.received;
    await phone.sync();
    await tablet.open();
    await tablet.sync();
    expect(servers.received, before);
  });

  test('more than one page arrives whole', () async {
    servers.page = 3;
    await phone.signIn('a@x.com');
    for (var i = 0; i < 10; i++) {
      await phone.marks.write('ch$i', DateTime(2026, 12, 2));
    }
    await phone.sync();
    await tablet.open();
    await tablet.signIn('a@x.com');
    await tablet.sync();
    expect(tablet.marks.read(), hasLength(10));
  });

  test('the later edit of a goal wins, and what the app does to one is no '
      'edit', () async {
    await phone.signIn('a@x.com');
    await phone.goals.save(goalOf('g', name: 'First', sources: {'s'}));
    await phone.sync();
    await tablet.open();
    await tablet.signIn('a@x.com');
    await tablet.sync();

    // Renamed here; there the goal only caught up with its page, later.
    await tablet.goals.save(
      tablet.goals.read().single.copyWith(name: 'Renamed'),
    );
    await tablet.sync();
    await phone.open();
    await phone.goals.save(
      phone.goals.read().single.adding([const GoalItem('new', followed: true)]),
    );
    await phone.account.note();
    expect(phone.account.hasUnsent, isFalse);
    await phone.sync();
    expect(names(phone), ['Renamed']);

    // Nor does it bring back a deleted one.
    await phone.goals.delete('g');
    await phone.sync();
    await tablet.open();
    await tablet.goals.save(
      tablet.goals.read().single.copyWith(usedAt: DateTime.now()),
    );
    await tablet.sync();
    expect(names(tablet), isEmpty);
    await phone.open();
    await phone.sync();
    expect(names(phone), isEmpty);
  });

  test('an edit made while the server is asked is not lost', () async {
    await phone.signIn('a@x.com');
    await phone.goals.save(goalOf('g', name: 'First'));
    servers.meanwhile = () async {};
    await phone.sync();
    await phone.goals.save(goalOf('g', name: 'Second'));
    servers.meanwhile = () => phone.goals.save(goalOf('g', name: 'Third'));
    await phone.sync();
    expect(names(phone), ['Third']);
    await tablet.open();
    await tablet.signIn('a@x.com');
    await tablet.sync();
    expect(names(tablet), ['Third']);
  });

  test('offline edits keep their time and are sent later', () async {
    await phone.signIn('a@x.com');
    await phone.sync();
    servers.online = false;
    await phone.goals.save(goalOf('g'));
    await expectLater(phone.sync(), throwsA(isA<AccountError>()));
    expect(phone.account.hasUnsent, isTrue);
    // Closed and opened again.
    await tablet.open();
    await phone.open();
    servers.online = true;
    await phone.sync();
    expect(phone.account.hasUnsent, isFalse);
    expect(servers.itemsOf('a@x.com').keys, contains(('goal', 'g')));
  });

  group("the device's own data", () {
    test('is put aside, and sent only when it is added', () async {
      await phone.goals.save(goalOf('mine'));
      await phone.signIn('a@x.com');
      expect(names(phone), isEmpty);
      expect(phone.account.aside.map((i) => i.kind), contains('goal'));
      await phone.sync();
      expect(servers.itemsOf('a@x.com').keys.map((k) => k.$1), {'setting'});

      // "Not now", then signed out: it is there again.
      await phone.account.signOut();
      expect(names(phone), ['mine']);
      expect(phone.account.aside, isEmpty);

      await phone.signIn('a@x.com');
      await phone.sync();
      await phone.account.addAside();
      expect(names(phone), ['mine']);
      expect(phone.account.aside, isEmpty);
      await phone.sync();
      expect(servers.itemsOf('a@x.com').keys, contains(('goal', 'mine')));

      // The account's now: it leaves with it.
      await phone.account.signOut();
      expect(names(phone), isEmpty);
    });

    test('becomes one with what the account has', () async {
      await phone.signIn('a@x.com');
      await phone.goals.save(
        goalOf(
          'theirs',
          name: 'New name',
          sources: {'nav:1'},
          createdAt: DateTime(2026, 12, 5),
          items: const [GoalItem('c1', seconds: 1)],
        ),
      );
      await phone.user.putPlace(_place(10, DateTime(2026, 12, 1)));
      await phone.sync();
      await phone.account.signOut();
      await phone.goals.save(
        goalOf(
          'mine',
          name: 'Old name',
          sources: {'nav:1'},
          createdAt: DateTime(2026, 11),
          items: const [GoalItem('c2', seconds: 1)],
        ),
      );
      await phone.goals.save(goalOf('other'));
      await phone.user.putPlace(_place(20, DateTime(2026, 12, 2)));
      await phone.signIn('a@x.com');
      await phone.sync();
      expect(
        (await phone.user.getPlaybackPosition('c1'))?.position.inSeconds,
        10,
      );
      await phone.account.addAside();
      final goals = {for (final g in phone.goals.read()) g.id: g};
      expect(goals.keys, {'theirs', 'other'});
      expect(goals['theirs']!.name, 'Old name');
      expect([for (final i in goals['theirs']!.items) i.id], ['c1', 'c2']);
      expect(
        (await phone.user.getPlaybackPosition('c1'))?.position.inSeconds,
        20,
      );
    });
  });

  test("nobody sees another's data; what wasn't sent waits, hidden", () async {
    await phone.signIn('a@x.com');
    await phone.sync();
    servers.online = false;
    await phone.goals.save(goalOf('of a'));
    await phone.account.signOut();
    expect(phone.data.all(), isEmpty);

    servers.online = true;
    await phone.signIn('b@x.com');
    await phone.sync();
    expect(phone.data.all(), isEmpty);
    expect(phone.account.aside, isEmpty);
    await phone.account.signOut();

    await phone.signIn('a@x.com');
    expect(names(phone), isEmpty);
    await phone.sync();
    expect(names(phone), ['of a']);
    expect(phone.account.hasUnsent, isFalse);
    expect(servers.itemsOf('a@x.com').keys, contains(('goal', 'of a')));
    expect(servers.itemsOf('b@x.com').keys, isNot(contains(('goal', 'of a'))));
  });

  group('a session that ended', () {
    setUp(() async {
      await phone.signIn('a@x.com');
      await phone.goals.save(goalOf('before'));
      await phone.sync();
      servers.sessions.clear();
      await phone.goals.save(goalOf('after'));
      await expectLater(phone.sync(), throwsA(isA<AccountError>()));
    });

    test('keeps everything, and goes on with the same account', () async {
      expect(phone.account.session?.ended, isTrue);
      expect(names(phone), ['after', 'before']);
      await phone.signIn('a@x.com');
      expect(names(phone), ['after', 'before']);
      expect(phone.account.aside, isEmpty);
      await phone.sync();
      expect(servers.itemsOf('a@x.com').keys, contains(('goal', 'after')));
    });

    test('with another account, is a sign-out first', () async {
      await phone.signIn('b@x.com');
      await phone.sync();
      expect(phone.data.all(), isEmpty);
      expect(phone.account.aside, isEmpty);
      await phone.account.signOut();
      await phone.signIn('a@x.com');
      await phone.sync();
      expect(names(phone), ['after', 'before']);
    });

    test('because the account was deleted: a new one asks', () async {
      servers.accounts.clear();
      await phone.signIn('a@x.com');
      expect(names(phone), isEmpty);
      expect(phone.account.aside.where((i) => i.kind == 'goal'), hasLength(2));
    });
  });

  test('a deleted account leaves its data here, or not', () async {
    await phone.goals.save(goalOf('own'));
    await phone.signIn('a@x.com');
    await phone.goals.save(goalOf('of the account'));
    await phone.sync();
    await phone.account.deleted(keep: true);
    expect(phone.account.session, isNull);
    expect(names(phone), ['of the account', 'own']);

    await phone.signIn('a@x.com');
    await phone.goals.save(goalOf('later'));
    await phone.account.deleted(keep: false);
    expect(names(phone), ['of the account', 'own']);
  });

  test("the account's settings win over the device's", () async {
    await phone.languages.write(['yi']);
    await phone.signIn('a@x.com');
    await phone.sync();
    await tablet.open();
    await tablet.languages.write(['en']);
    await tablet.signIn('a@x.com');
    await tablet.sync();
    expect(tablet.languages.read(), ['yi']);
    await tablet.account.signOut();
    expect(tablet.languages.read(), ['yi']);
  });

  test('a switch that was cut short is finished at the next start', () async {
    await phone.goals.save(goalOf('mine'));
    await phone.signIn('a@x.com');
    await phone.sync();
    // As if the app closed right after the sign-out was begun.
    await Hive.box<String>('account').put('switching', 'out');
    await phone.goals.save(goalOf('of the account'));
    await tablet.open();
    await phone.open();
    expect(phone.account.session, isNull);
    expect(names(phone), ['mine']);
  });

  test('a box that was lost comes back, and deletes nothing', () async {
    await phone.signIn('a@x.com');
    await phone.user.addFavorite(_one, 'One');
    await phone.sync();
    await tablet.open();
    final file = File('${phone.folder.path}/favorites_v2.hive');
    await file.writeAsBytes([
      ...List.filled(4, 1),
      ...await file.readAsBytes(),
    ]);
    await phone.open();
    await phone.sync();
    expect(phone.user.allFavorites.single.title, 'One');
  });

  test('what was lost is still known at the next start, and edits that were '
      'waiting stay', () async {
    await phone.signIn('a@x.com');
    await phone.user.addFavorite(_one, 'One');
    await phone.sync();
    servers.online = false;
    await phone.goals.save(goalOf('waits'));
    await phone.account.note();
    await Device.closeAll();
    // As if the app closed while it opened its boxes.
    Hive.init(phone.folder.path);
    await noteLostBox('favorites_v2');
    await Hive.deleteBoxFromDisk('favorites_v2');
    await Hive.close();

    await phone.open();
    expect(phone.account.hasUnsent, isTrue);
    servers.online = true;
    await phone.sync();
    expect(phone.user.allFavorites.single.title, 'One');
    expect(servers.itemsOf('a@x.com').keys, contains(('goal', 'waits')));
    expect(phone.data.user.lostSome, isTrue);
    await tablet.open();
    await phone.open();
    expect(phone.data.lostSome, isFalse);
  });

  test("what is edited before the account's data came is not lost", () async {
    await phone.signIn('a@x.com');
    await phone.goals.save(goalOf('early'));
    await phone.languages.write(['en']);
    servers.online = false;
    await expectLater(phone.sync(), throwsA(isA<AccountError>()));
    await phone.account.note();
    expect(phone.account.hasUnsent, isTrue);
    await tablet.open();
    await phone.open();
    servers.online = true;
    await phone.sync();
    expect(servers.itemsOf('a@x.com').keys, contains(('goal', 'early')));
  });

  test(
    'of an edit here and a later one elsewhere, the later is kept',
    () async {
      await phone.signIn('a@x.com');
      await phone.goals.save(goalOf('g', name: 'First'));
      await phone.sync();
      servers.online = false;
      await phone.goals.save(goalOf('g', name: 'Here'));
      await phone.account.note();
      servers.online = true;
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await tablet.open();
      await tablet.signIn('a@x.com');
      await tablet.sync();
      await tablet.goals.save(goalOf('g', name: 'There'));
      await tablet.sync();
      await phone.open();
      await phone.sync();
      expect(names(phone), ['There']);
      expect(phone.account.hasUnsent, isFalse);
    },
  );

  test('a page that was cut short is finished, and is no edit', () async {
    await phone.signIn('a@x.com');
    await phone.goals.save(goalOf('g'));
    await phone.sync();
    await tablet.open();
    await tablet.signIn('a@x.com');
    await tablet.sync();
    // Closed after the journal had the page, and before the goals did.
    final item = tablet.data.all().firstWhere((i) => i.kind == 'goal');
    await Hive.box<String>('account').put(
      'applying',
      jsonEncode({
        'items': [item],
        'rev': servers.itemsOf('a@x.com').length,
        'waiting': false,
      }),
    );
    await tablet.goals.delete('g');
    await phone.open();
    await tablet.open();
    expect(names(tablet), ['g']);
    await tablet.sync();
    expect(servers.itemsOf('a@x.com')[('goal', 'g')]!['value'], isNotNull);
  });

  test('a goal too long to send goes without what it follows', () async {
    await phone.signIn('a@x.com');
    await phone.goals.save(
      goalOf(
        'big',
        sources: {'nav:1'},
        items: [
          const GoalItem('own'),
          for (var i = 0; i < 12000; i++)
            GoalItem('lecture-number-$i', followed: true),
        ],
      ),
    );
    await phone.sync();
    expect(phone.account.hasUnsent, isFalse);
    expect(phone.goals.read().single.items, hasLength(12001));
    await tablet.open();
    await tablet.signIn('a@x.com');
    await tablet.sync();
    expect(tablet.goals.read().single.items.single.id, 'own');
  });

  test('one that is too long all the same says so', () async {
    await phone.signIn('a@x.com');
    await phone.goals.save(goalOf('big', name: 'x' * 210000));
    await phone.goals.save(goalOf('small'));
    await expectLater(phone.sync(), throwsA(isA<AccountError>()));
    expect(servers.itemsOf('a@x.com').keys, contains(('goal', 'small')));
    expect(phone.account.syncedAt, isNull);
  });

  test('signing out ends a sync that hangs', () async {
    await phone.signIn('a@x.com');
    servers.meanwhile = () => Completer<void>().future;
    final hangs = expectLater(phone.sync(), throwsA(isA<AccountError>()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await phone.account.signOut().timeout(const Duration(seconds: 2));
    await hangs;
    expect(phone.account.session, isNull);
  });

  test('recents that make room for others are not deleted', () async {
    await phone.signIn('a@x.com');
    for (var i = 0; i < 205; i++) {
      await phone.user.putRecent(
        RecentItem(
          targetKey: 'lecture:$i',
          title: '$i',
          playedAt: DateTime(2026, 12).add(Duration(minutes: i)),
        ),
      );
      if (i == 199) await phone.sync();
    }
    await phone.sync();
    final recents = servers
        .itemsOf('a@x.com')
        .entries
        .where((e) => e.key.$1 == 'recent');
    expect(recents, hasLength(205));
    expect(recents.where((e) => e.value['value'] == null), isEmpty);
    expect(phone.user.allRecents, hasLength(200));
  });

  test('addresses, and what they were meant to be', () {
    expect(emailAddress(' \u2066a.b@x.co.il\u2069 '), 'a.b@x.co.il');
    expect(emailAddress('a@x'), isNull);
    expect(emailAddress('a b@x.com'), isNull);
    expect(likelyMeant('a@gmial.com'), 'a@gmail.com');
    expect(likelyMeant('a@gmail.com'), isNull);
  });
}

PlaybackPositionItem _place(int seconds, DateTime at) => PlaybackPositionItem(
  lectureId: 'c1',
  position: Duration(seconds: seconds),
  duration: const Duration(minutes: 5),
  updatedAt: at,
);
