import 'package:text_shell/text_shell_plugin.dart';

import '../data/study_settings.dart';
import '../data/study_source.dart';
import '../providers/study_providers.dart';

/// The study guide, as a reader plugin: its data source and preferences
/// for now; its pane (`wrapBody`) and its reading option come with the
/// widgets. Closed beta only: an app passes it to `textShellOverrides`
/// behind `if (studyGuideEnabled)` (feature_flags), never otherwise.
class StudyGuidePlugin extends ReaderPlugin {
  const StudyGuidePlugin({required this.source});

  /// Where the guides come from (`PublishedStudySource` in an app).
  final StudySource source;

  @override
  String get id => 'studyGuide';

  @override
  List<Override> get overrides => [
    studySourceProvider.overrideWithValue(source),
  ];

  @override
  List<TextPref<Object>> get prefs => studyGuidePrefs;
}
