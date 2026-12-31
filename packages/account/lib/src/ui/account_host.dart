import 'dart:async';

import 'package:app_shell/app_shell.dart' show openedLinksProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:go_router/go_router.dart';

import '../account_notifier.dart';
import '../sign_in_links.dart';
import 'account_scaffold.dart';

/// Keeps what is saved in sync while the app runs; put it around the app.
/// Someone who left for the code in their email, and whose device closed the
/// app meanwhile, comes back to where it is typed. The link in that email opens
/// the app here.
class AccountHost extends ConsumerStatefulWidget {
  const AccountHost({super.key, required this.router, required this.child});

  final ProviderListenable<GoRouter> router;
  final Widget child;

  @override
  ConsumerState<AccountHost> createState() => _AccountHostState();
}

class _AccountHostState extends ConsumerState<AccountHost> {
  late final StreamSubscription<Uri> _links;
  var _started = false;

  @override
  void initState() {
    super.initState();
    _links = ref.read(openedLinksProvider).listen(_open, onError: (_) {});
    // Once: whoever left it then meant to.
    if (!ref.read(accountProvider.notifier).takeReopening()) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(ref.read(widget.router).push(accountPath));
    });
  }

  @override
  void dispose() {
    unawaited(_links.cancel());
    super.dispose();
  }

  void _open(Uri uri) {
    final link = ref.read(accountProvider.notifier).signInLink(uri);
    if (link == null) return;
    final starting = !_started;
    _started = true;
    // Not tapped now: `AccountStore.usedLinks`.
    if (starting && ref.read(accountProvider.notifier).isUsedUp(link)) return;
    // The app's first frame, and the page that it came back to, go before.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted) return;
        final router = ref.read(widget.router);
        final session = ref.read(accountProvider).session;
        if (session != null && !session.ended && session.email == link.email) {
          // The link of a sign-in that is done, tapped again.
          if (!router.state.uri.path.startsWith(accountPath)) {
            unawaited(router.push(accountPath));
          }
        } else if (!ref.read(signInLinksProvider).give(link)) {
          unawaited(router.push(signInPath));
        }
      })
      ..scheduleFrame();
  }

  @override
  Widget build(BuildContext context) {
    // Alive as long as the app; it rebuilds nothing here.
    ref.listen(accountProvider, (_, _) {});
    return widget.child;
  }
}
