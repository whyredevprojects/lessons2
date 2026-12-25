import 'dart:async';

import 'package:text_shell/text_shell_testing.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  disableFontFetching();
  await testMain();
}
