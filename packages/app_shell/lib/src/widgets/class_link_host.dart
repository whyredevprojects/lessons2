import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../library_config.dart';
import '../opened_links.dart';
import '../router/app_router.dart';
import '../router/library_paths.dart';
import '../router/navigation_utils.dart';

/// Opens the links to classes that the listener taps (`LibraryConfig.classLinks`);
/// put it around the app. It shows the class and plays nothing: a link can be
/// tapped where sound is unwelcome.
class ClassLinkHost extends ConsumerStatefulWidget {
  const ClassLinkHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ClassLinkHost> createState() => _ClassLinkHostState();
}

class _ClassLinkHostState extends ConsumerState<ClassLinkHost> {
  late final StreamSubscription<Uri> _links;

  @override
  void initState() {
    super.initState();
    _links = ref.read(openedLinksProvider).listen(_open, onError: (_) {});
  }

  @override
  void dispose() {
    unawaited(_links.cancel());
    super.dispose();
  }

  void _open(Uri link) {
    final linked = ref.read(libraryConfigProvider).classLinks?.read(link);
    if (linked == null) return;
    // The app's first frame goes before.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted) return;
        openFromOutside(
          ref.read(appRouterProvider),
          LibraryPaths.target(linked.target, at: linked.at),
        );
      })
      ..scheduleFrame();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
