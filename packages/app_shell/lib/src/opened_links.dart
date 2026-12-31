import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether tapped links open this app: never its web version.
bool get opensLinks =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// The links that opened the app, that which started it among them: the
/// plugin keeps those from before the first listener. Whoever wants them
/// listens from the app's first frame, and takes only its own.
final openedLinksProvider = Provider<Stream<Uri>>(
  (ref) => opensLinks ? AppLinks().uriLinkStream : const Stream.empty(),
);
