import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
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
  }) : sourceOf = null;

  /// With a source that depends on other providers (the language the guides
  /// are read in, say): [sourceOf] watches them.
  const StudyGuidePlugin.watching(
    StudySource Function(Ref ref) this.sourceOf, {
    this.hasTranslation = true,
    this.defaultSeries,
    this.anyTeacher = false,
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
  List<SettingsRow> get settings => [_setting];

  /// The view's switch, once there is any guide it could show (or it is on
  /// already, to turn it off). A library's guides aren't known up front
  /// ([LibraryStudySource]), but an app has one only for guides it has.
  Widget? _setting(BuildContext context, WidgetRef ref) {
    final on = ref.watch(studyGuideViewPref.provider);
    if (!on && ref.watch(studySourceProvider) is! LibraryStudySource) {
      final index = ref.watch(studyIndexProvider).value;
      if (index == null || index.series.isEmpty) return null;
    }
    final words = context.l10n;
    return SwitchListTile(
      key: const ValueKey('settings-study-guide'),
      title: Text(words.studyGuides),
      subtitle: Text(
        hasTranslation
            ? words.studyGuidesWithTranslation
            : words.studyGuidesDetail,
      ),
      value: on,
      onChanged: (v) => ref.read(studyGuideViewPref.provider.notifier).set(v),
    );
  }

  @override
  Widget wrapBody(BuildContext context, ReaderScope scope, Widget text) =>
      StudyGuideBody(
        key: const ValueKey('study-guide-body'),
        scope: scope,
        text: text,
      );
}
