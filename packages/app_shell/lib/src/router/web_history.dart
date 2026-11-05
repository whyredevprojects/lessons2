import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import 'browser_history_go_stub.dart'
    if (dart.library.js_interop) 'browser_history_go_web.dart';

/// On the web, the app's own Back (the app bar's back button, a
/// breadcrumb) goes back through the browser's history when that history
/// holds exactly the pages being left, so the browser's Back and Forward
/// keep matching the app. A plain pop there would add a new history entry
/// instead, and the browser's Back would then return to the page just left.
///
/// Every history entry go_router writes holds its whole stack, so going
/// back an entry restores the page under the current one, when that entry
/// is the one written just before the current page was pushed. This
/// tracks, for each page on the stack, whether it was: pushed over the
/// page under it as a new entry, with nothing written to the history since
/// that it can't follow. Anything else (a jump, a tab switch, a replace, a
/// pop that didn't go through the history) forgets them, and Back falls
/// back to a pop.
class WebBackHistory {
  WebBackHistory._(this._router, this._historyGo) {
    _keys = _pageKeys(_router);
    _router.routeInformationProvider.addListener(_onRouteInformation);
    _router.routerDelegate.addListener(_onConfiguration);
  }

  final GoRouter _router;
  final void Function(int delta) _historyGo;

  /// Page keys of the stack, bottom first, through the shells' tabs.
  late List<LocalKey> _keys;

  /// Pages pushed over the one under them as the next history entry.
  final _pushedOverPrevious = <LocalKey>{};

  /// The next stack change comes from route information (the browser, or
  /// go/push/restore), not from a pop.
  bool _fromRouteInformation = false;

  static final _attached = Expando<WebBackHistory>();

  /// Stands in for the browser's `history.go` in tests (they run off the
  /// web); setting it also makes shells track their router as on the web.
  @visibleForTesting
  static void Function(int delta)? debugHistoryGo;

  /// Tracks [router] on the web (or under [debugHistoryGo]).
  static void attach(GoRouter router) {
    final go = debugHistoryGo ?? (kIsWeb ? browserHistoryGo : null);
    if (go != null) _attached[router] = WebBackHistory._(router, go);
  }

  /// Goes back [pages] pages in the current stack through the browser's
  /// history, when the history holds exactly them; false (nothing done)
  /// otherwise, and off the web.
  static bool goBack(GoRouter router, int pages) =>
      _attached[router]?._goBack(pages) ?? false;

  bool _goBack(int pages) {
    if (pages < 1 || pages >= _keys.length) return false;
    final leaving = _keys.sublist(_keys.length - pages);
    if (!leaving.every(_pushedOverPrevious.contains)) return false;
    _historyGo(-pages);
    return true;
  }

  void _onRouteInformation() => _fromRouteInformation = true;

  void _onConfiguration() {
    final fromRouteInformation = _fromRouteInformation;
    _fromRouteInformation = false;
    final before = _keys;
    final after = _keys = _pageKeys(_router);

    if (_startsWith(after, before) && after.length == before.length + 1) {
      // One page more: pushed as a new entry (or the browser's Forward to
      // one), unless it is the same location, which go_router doesn't
      // write as a new entry.
      final top = _topMatch(_router);
      if (fromRouteInformation &&
          top is ImperativeRouteMatch &&
          top.matches.uri.path != _previousTopPath) {
        _pushedOverPrevious.add(after.last);
      } else {
        _pushedOverPrevious.clear();
      }
    } else if (_startsWith(before, after) && after.length < before.length) {
      // Pages fewer: through the history (the browser's Back, or [goBack])
      // the entries below still match; a pop wrote a new entry, so none do.
      if (fromRouteInformation) {
        _pushedOverPrevious.removeAll(before.sublist(after.length));
      } else {
        _pushedOverPrevious.clear();
      }
    } else if (!listEquals(before, after)) {
      _pushedOverPrevious.clear();
    }
    _previousTopPath = _topMatch(_router)?.matchedLocation;
  }

  String? _previousTopPath;

  static bool _startsWith(List<LocalKey> list, List<LocalKey> prefix) =>
      list.length >= prefix.length &&
      listEquals(list.sublist(0, prefix.length), prefix);

  static List<LocalKey> _pageKeys(GoRouter router) {
    final keys = <LocalKey>[];
    void walk(List<RouteMatchBase> matches) {
      for (final m in matches) {
        if (m is ShellRouteMatch) {
          walk(m.matches);
        } else {
          keys.add(m.pageKey);
        }
      }
    }

    walk(router.routerDelegate.currentConfiguration.matches);
    return keys;
  }

  static RouteMatchBase? _topMatch(GoRouter router) {
    RouteMatchBase? top =
        router.routerDelegate.currentConfiguration.matches.lastOrNull;
    while (top is ShellRouteMatch) {
      top = top.matches.lastOrNull;
    }
    return top;
  }
}
