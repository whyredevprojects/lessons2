import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell_plugin.dart';

import '../data/study_settings.dart';
import '../data/study_source.dart';
import '../providers/study_providers.dart';
import 'study_guide_body.dart';

/// A string in a compiled app only when the study guide's own code is: the
/// plugin keys its body with it. CI (`tool/ci/verify_gate.sh`) searches
/// every built artifact for it, and fails one without it: every build has
/// the study guide.
const studyGuideCodeMarker = 'SHY-STUDY-GUIDE-PLUGIN-CODE';

/// The study guide, as a reader plugin: its data source, its preferences,
/// its reading options ("Study guide view", and its "Translation") and its pane beside the text
/// ([StudyGuideBody]). Every build has it; what it shows is its [source]'s
/// edition (`StudyEdition`): the public one, or the beta export in the
/// closed beta.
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

  @override
  List<ReadingOption> get readingOptions => const [
    StudyGuideOption(),
    StudyTranslationOption(),
  ];

  @override
  Widget wrapBody(BuildContext context, ReaderScope scope, Widget text) =>
      StudyGuideBody(
        key: const ValueKey(studyGuideCodeMarker),
        scope: scope,
        text: text,
      );
}
