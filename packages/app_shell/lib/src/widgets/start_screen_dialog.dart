import 'package:material_ui/material_ui.dart';

/// Asks whether the app should open on the tab [label] (long-press on a
/// tab). True when confirmed.
Future<bool> confirmStartScreen(BuildContext context, String label) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder:
        (ctx) => AlertDialog(
          title: const Text('Set start screen'),
          content: Text('Open the app to $label by default?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Set'),
            ),
          ],
        ),
  );
  return confirmed ?? false;
}
