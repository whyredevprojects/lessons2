import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The text [words], whatever invisible direction marks it has in it.
Finder findWords(String words) => find.byWidgetPredicate(
  (w) =>
      w is Text && w.data?.replaceAll(RegExp('[\u2066-\u2069]'), '') == words,
  description: 'the text "$words"',
);
