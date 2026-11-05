import 'package:web/web.dart' as web;

/// The browser's `history.go`.
void browserHistoryGo(int delta) => web.window.history.go(delta);
