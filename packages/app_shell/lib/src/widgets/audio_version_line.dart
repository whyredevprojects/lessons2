import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

/// The line under a class's player about the app's [AlternateAudio]: offers
/// it, or the way back to the original, for every class. Nothing for a
/// class without it.
class AudioVersionLine extends ConsumerWidget {
  const AudioVersionLine({super.key, required this.lecture});

  final Lecture lecture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alternate = ref.watch(alternateAudioProvider);
    if (alternate == null ||
        lecture.mediaFor(alternate.id)?.version != alternate.id ||
        lecture.playableMedia?.version == alternate.id) {
      return const SizedBox.shrink();
    }
    final preferred = ref.watch(preferredAudioVersionProvider);
    final download = ref.watch(
      downloadIndexProvider.select((index) => index[lecture.id]),
    );
    // A download plays as it was saved, whatever was chosen since.
    if (download != null &&
        download.isFinished &&
        download.audioVersion != preferred) {
      return AudioVersionNote(
        text: preferred == null
            ? 'Your download of this class is not the original. To switch, '
                  'remove it and download it again.'
            : 'Your download of this class is the original. To switch, '
                  'remove it and download it again.',
      );
    }
    final notifier = ref.read(appSettingsProvider.notifier);
    return preferred == null
        ? AudioVersionNote(
            text: alternate.offer,
            actionLabel: 'Listen to it',
            onAction: () => notifier.setAudioVersion(alternate.id),
          )
        : AudioVersionNote(
            text: alternate.active,
            actionLabel: 'Listen to the original',
            onAction: () => notifier.setAudioVersion(null),
          );
  }
}
