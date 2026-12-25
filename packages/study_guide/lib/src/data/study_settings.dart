import 'package:text_shell/text_shell_plugin.dart';

/// The study guide's preferences, stored in the text shell's settings
/// beside the core's (`TextPref`, keys `studyGuide.<name>`; on users'
/// devices, never change one).

/// Whether the reader shows the study guide view (where there is a guide).
/// Off until turned on, unless the app says (`StudyGuidePlugin.onByDefault`).
final studyGuideViewPref = TextPref<bool>('studyGuide.enabled', false);

/// Whether the guide shows its passages' translation (the phrase tables,
/// and the line being read's phrases above the current block). Off, the
/// guide is its explanation alone.
final studyTranslationPref = TextPref<bool>('studyGuide.translation', true);

/// Whether the text and the guide are kept scrolled together: scrolling one
/// brings the other to the same passage once it comes to rest. Off by
/// default.
final studyScrollTogetherPref = TextPref<bool>(
  'studyGuide.scrollTogether',
  false,
);

/// Whether the reader has unlocked the advanced series' guides (a hidden
/// gesture in the reading options; see `SecretHold`). Until then they are
/// never shown, and their option is hidden.
final studyAdvancedUnlockedPref = TextPref<bool>(
  'studyGuide.advancedUnlocked',
  false,
);

/// Whether the advanced series' guides are shown, once unlocked.
final studyAdvancedPref = TextPref<bool>('studyGuide.advanced', true);

/// The text pane's share of the body when the panes are stacked (phones,
/// portrait tablets).
final studyStackRatioPref = TextPref<double>(
  'studyGuide.stackRatio',
  defaultStackRatio,
);

/// The text pane's share of the width when the panes are side by side.
final studySideRatioPref = TextPref<double>(
  'studyGuide.sideRatio',
  defaultSideRatio,
);

/// Every preference the plugin stores.
final studyGuidePrefs = <TextPref<Object>>[
  studyGuideViewPref,
  studyTranslationPref,
  studyScrollTogetherPref,
  studyAdvancedUnlockedPref,
  studyAdvancedPref,
  studyStackRatioPref,
  studySideRatioPref,
];

/// About a third of a phone's body, a little over: at a third, the chapter's
/// heading left the text two or three lines at the top of a chapter.
const defaultStackRatio = 0.38;
const defaultSideRatio = 0.42;

/// The smallest and largest share of the body the text pane takes.
const minTextRatio = 0.2;
const maxTextRatio = 0.7;

/// [ratio] (a stored share) within [minTextRatio]..[maxTextRatio]; anything
/// not a finite number reads as [fallback].
double clampTextRatio(double ratio, {double fallback = defaultStackRatio}) =>
    ratio.isFinite ? ratio.clamp(minTextRatio, maxTextRatio) : fallback;
