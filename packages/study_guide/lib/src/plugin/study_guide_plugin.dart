import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  const StudyGuidePlugin({
    required StudySource this.source,
    this.hasTranslation = true,
    this.defaultSeries,
    this.anyTeacher = false,
    this.onByDefault = false,
  }) : sourceOf = null;

  /// With a source that depends on other providers (the language the guides
  /// are read in, say): [sourceOf] watches them.
  const StudyGuidePlugin.watching(
    StudySource Function(Ref ref) this.sourceOf, {
    this.hasTranslation = true,
    this.defaultSeries,
    this.anyTeacher = false,
    this.onByDefault = false,
  }) : source = null;

  /// Where the guides come from (`PublishedStudySource`, say), unless
  /// [sourceOf] gives them.
  final StudySource? source;
  final StudySource Function(Ref ref)? sourceOf;

  /// Whether the guides have a phrase by phrase translation of the text;
  /// without it, no option or description offers one.
  final bool hasTranslation;

  /// The catalog series whose guide shows on a chapter (by its key) none of the text's
  /// classes read ([studyDefaultSeriesProvider]).
  final String? Function(Ref ref, String chapterKey)? defaultSeries;

  /// Whether a chapter the reader's teacher has no guide of shows another
  /// teacher's, the index's first: for an app with many teachers, where a
  /// reader can't know which of them has one. Never over the class in the
  /// player.
  final bool anyTeacher;

  /// Whether the view is on until the reader turns it off. A reader's own
  /// choice, once made, stands either way.
  final bool onByDefault;

  @override
  String get id => 'studyGuide';

  @override
  List<Override> get overrides => [
    if (source case final source?)
      studySourceProvider.overrideWithValue(source)
    else
      studySourceProvider.overrideWith(sourceOf!),
    if (defaultSeries case final series?)
      studyDefaultSeriesProvider.overrideWith(series),
    if (anyTeacher) studyAnyTeacherProvider.overrideWithValue(true),
    if (onByDefault)
      studyGuideViewPref.provider.overrideWith(
        () => TextPrefNotifier(TextPref(studyGuideViewPref.key, true)),
      ),
  ];

  @override
  List<TextPref<Object>> get prefs => studyGuidePrefs;

  @override
  List<ReadingOption> get readingOptions => [
    StudyGuideOption(hasTranslation: hasTranslation),
    if (hasTranslation) const StudyTranslationOption(),
    const StudyScrollTogetherOption(),
  ];

  @override
  Widget wrapBody(BuildContext context, ReaderScope scope, Widget text) =>
      StudyGuideBody(
        key: const ValueKey('study-guide-body'),
        scope: scope,
        text: text,
      );
}
