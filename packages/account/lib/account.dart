/// Signing in to a Torah Learning Tools account, and syncing what the listener
/// saved between their devices.
///
/// An app opens an [AccountStore] before it runs, adds [accountOverrides] to
/// its `ProviderScope`, puts [AccountHost] around itself, and adds
/// [accountPages], [AccountMenuItem] and [AccountSettingsItem] to its
/// `LibraryConfig` and [accountGoalsNote] to its `goalsOverrides`.
library;

import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:go_router/go_router.dart';

import 'src/account_api.dart';
import 'src/account_notifier.dart';
import 'src/account_store.dart';
import 'src/ui/account_page.dart';
import 'src/ui/account_scaffold.dart';
import 'src/ui/add_data_page.dart';
import 'src/ui/add_passkey_page.dart';
import 'src/ui/delete_page.dart';
import 'src/ui/sign_in_page.dart';

export 'src/account_api.dart' show AccountApi, isStagingPage;
export 'src/account_notifier.dart' show accountTokenProvider;
export 'src/account_store.dart' show AccountStore;
export 'src/saved_data.dart' show SavedData;
export 'src/ui/account_host.dart' show AccountHost;
export 'src/ui/account_scaffold.dart' show openSignIn;
export 'src/ui/offers.dart'
    show AccountMenuItem, AccountSettingsItem, accountGoalsNote;

/// [name] is the app's name as its sign-in page says it, and [privacy] its
/// link to its privacy policy.
List<Override> accountOverrides({
  required AccountStore store,
  required AccountApi api,
  required String name,
  Widget? privacy,
}) => [
  accountStoreProvider.overrideWithValue(store),
  accountApiProvider.overrideWithValue(api),
  accountAppNameProvider.overrideWithValue(name),
  accountPrivacyProvider.overrideWithValue(privacy),
];

/// The account's pages, for `LibraryConfig.fullPages`.
List<RouteBase> accountPages() => [
  GoRoute(
    path: accountPath,
    builder: (context, state) => const AccountPage(),
    routes: [
      GoRoute(path: 'sign-in', builder: (context, state) => const SignInPage()),
      GoRoute(path: 'add', builder: (context, state) => const AddDataPage()),
      GoRoute(
        path: 'passkey',
        builder: (context, state) => const AddPasskeyPage(),
      ),
      GoRoute(
        path: 'delete',
        builder: (context, state) => const DeleteAccountPage(),
      ),
    ],
  ),
];
