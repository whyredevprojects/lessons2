import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell_plugin.dart';

import '../data/study_settings.dart';
import '../data/study_source.dart';
import '../providers/study_providers.dart';
import 'study_guide_body.dart';

/// The study guide, as a reader plugin: its data source, its preferences,
/// its reading options ("Study guide view", with the advanced series' switch
/// once unlocked, its "Translation" and "Keep text and guide together")
/// and its pane beside the text
/// ([StudyGuideBody]).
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
    StudyScrollTogetherOption(),
  ];

  @override
  Widget wrapBody(BuildContext context, ReaderScope scope, Widget text) =>
      StudyGuideBody(
        key: const ValueKey('study-guide-body'),
        scope: scope,
        text: text,
      );
}
