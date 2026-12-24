import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../test_keys.dart';

/// A quiet line about which version of the audio plays, with what changes
/// it, if anything.
class AudioVersionNote extends StatelessWidget {
  const AudioVersionNote({
    super.key,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = actionLabel;
    return Padding(
      key: TestKeys.audioVersionNote,
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (label != null)
            TextButton(
              key: TestKeys.audioVersionAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                textStyle: theme.textTheme.bodySmall,
              ),
              onPressed: onAction,
              child: Text(label),
            ),
        ],
      ),
    );
  }
}

@Preview(name: 'AudioVersionNote')
Widget previewAudioVersionNote() => AudioVersionNote(
  text: 'A version with the sound improved is also available',
  actionLabel: 'Listen to it',
  onAction: () {},
);
