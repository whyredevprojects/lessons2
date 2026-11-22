/// The text shell's seam for per-app features: what a package that adds to
/// how the book is read (its own preferences, and later its layout and
/// reader plugins) builds on. Such packages import this library and
/// `text_shell.dart`, never `src/`.
library;

export 'src/plugin/text_pref.dart';
