import 'package:hive_ce/hive_ce.dart';

/// Opens the box [name], and says whether records at its end were lost (the
/// device lost power as they were written, say). Hive cuts those off without
/// a word; whoever takes a missing record for a deleted one has to know.
Future<({Box<T> box, bool lost})> openWholeBox<T>(String name) async {
  try {
    return (
      box: await Hive.openBox<T>(name, crashRecovery: false),
      lost: false,
    );
  } on Object {
    // On IO the failed box may still hold the lock file: once more.
    final box = await Hive.openBox<T>(name)
        .catchError((Object _) => Hive.openBox<T>(name));
    return (box: box, lost: true);
  }
}
