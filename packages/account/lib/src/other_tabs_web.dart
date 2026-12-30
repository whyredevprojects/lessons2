import 'dart:js_interop';

import 'package:web/web.dart' as web;

final _channel = web.BroadcastChannel('account');

/// Says that another person's data is on the device now. The app's other tabs
/// have what was there before in memory, and would write it back.
void tellOtherTabs() => _channel.postMessage('switched'.toJS);

/// Starts this tab again when another one says so; returns what stops it.
void Function() onOtherTab() {
  _channel.onmessage = ((web.Event _) => web.window.location.reload()).toJS;
  return () => _channel.onmessage = null;
}
