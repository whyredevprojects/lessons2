import 'package:flutter/material.dart';

/// Shows the transcript and topic outline of the class [lectureId] (the one
/// playing) over the current page. (Skeleton: not built yet.)
Future<void> showLecturePanels(
  BuildContext context, {
  required String lectureId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (_) => const SizedBox(
      height: 200,
      child: Center(child: Text('Transcript and topics are not built yet')),
    ),
  );
}
