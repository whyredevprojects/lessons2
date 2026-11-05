import 'dart:async';

import 'package:google_fonts/google_fonts_lite.dart';

/// Tests never fetch fonts: text falls back to the test font.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFontsLite.config.allowRuntimeFetching = false;
  await testMain();
}
