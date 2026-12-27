import 'package:app_shell/app_shell.dart';
import 'package:l10n/l10n.dart';

/// Each recording's second copy, with the sound improved by AI. The original
/// is the default; the wording is the websites'.
AlternateAudio improvedAudio(AppLocalizations words) => AlternateAudio(
  id: improvedAudioId,
  title: words.pick(en: 'Sound improved by AI', he: 'שיפור הצליל באמצעות AI'),
  description: words.pick(
    en: 'Removes noise and hiss. Now and then it can change how a word sounds.',
    he: 'מסיר רעשים ורחשים. לעיתים הוא עלול לשנות את צלילה של מילה.',
  ),
  offer: words.pick(
    en: 'A version with the sound improved by AI is also available',
    he: 'יש גם גרסה שהצליל בה שופר באמצעות AI',
  ),
  active: words.pick(
    en: 'Playing the version with the sound improved by AI',
    he: 'מתנגנת הגרסה שהצליל בה שופר באמצעות AI',
  ),
);

/// Saved on listeners' devices: never rename.
const improvedAudioId = 'improved';
