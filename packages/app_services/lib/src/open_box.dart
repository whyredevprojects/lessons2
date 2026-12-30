import 'package:hive_ce/hive_ce.dart';

/// On users' devices: never rename.
const _lostBoxesName = 'lost_boxes';

Future<Box<bool>> _lostBoxes() => Hive.openBox<bool>(_lostBoxesName);

/// Opens the box [name], and says whether records at its end were lost (the
/// device lost power as they were written, say). Hive cuts those off without
/// a word; whoever takes a missing record for a deleted one has to know. It
/// says so each time until [forgetLostBoxes], since the app may be closed
/// before anyone did something about it.
Future<({Box<T> box, bool lost})> openWholeBox<T>(String name) async {
  try {
    final box = await Hive.openBox<T>(name, crashRecovery: false);
    return (box: box, lost: (await _lostBoxes()).containsKey(name));
  } on Object {
    // Before what is left is made to look whole.
    await noteLostBox(name);
    // On IO the failed box may still hold the lock file: once more.
    final box = await Hive.openBox<T>(name)
        .catchError((Object _) => Hive.openBox<T>(name));
    return (box: box, lost: true);
  }
}

/// Has [openWholeBox] say that [name] lost something.
Future<void> noteLostBox(String name) async =>
    (await _lostBoxes()).put(name, true);

/// What was lost has been seen to.
Future<void> forgetLostBoxes() async => (await _lostBoxes()).clear();
