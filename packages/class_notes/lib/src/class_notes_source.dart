import 'model.dart';

/// Where an app's class notes come from.
abstract interface class ClassNotesSource {
  /// The notes on the class [lectureId], or null when it has none. Called
  /// when the class's page opens. If it throws, the page shows no notes.
  Future<ClassNotes?> notesFor(String lectureId);
}
