import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:go_router/go_router.dart';

import '../account_notifier.dart';
import 'account_scaffold.dart';

/// Keeps what is saved in sync while the app runs; put it around the app.
/// Someone who left for the code in their email, and whose device closed the
/// app meanwhile, comes back to where it is typed.
class AccountHost extends ConsumerStatefulWidget {
  const AccountHost({super.key, required this.router, required this.child});

  final ProviderListenable<GoRouter> router;
  final Widget child;

  @override
  ConsumerState<AccountHost> createState() => _AccountHostState();
}

class _AccountHostState extends ConsumerState<AccountHost> {
  @override
  void initState() {
    super.initState();
    // Once: whoever left it then meant to.
    if (!ref.read(accountProvider.notifier).takeReopening()) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(ref.read(widget.router).push(accountPath));
    });
  }

  @override
  Widget build(BuildContext context) {
    // Alive as long as the app; it rebuilds nothing here.
    ref.listen(accountProvider, (_, _) {});
    return widget.child;
  }
}
