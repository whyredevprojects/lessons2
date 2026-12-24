import 'package:app_shell/app_shell.dart';

/// Each recording's second copy, with the sound improved by AI. The original
/// is the default; the wording is the websites'.
const improvedAudio = AlternateAudio(
  // Saved on listeners' devices: never rename.
  id: 'improved',
  title: 'Sound improved by AI',
  description:
      'Removes noise and hiss. Now and then it can change how a word sounds.',
  offer: 'A version with the sound improved by AI is also available',
  active: 'Playing the version with the sound improved by AI',
);
