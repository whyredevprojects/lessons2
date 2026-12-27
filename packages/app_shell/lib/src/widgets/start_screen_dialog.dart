import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Asks whether the app should open on the tab [label] (long-press on a
/// tab). True when confirmed.
Future<bool> confirmStartScreen(BuildContext context, String label) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.l10n.setStartScreen),
      content: Text(ctx.l10n.openAppTo(label)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(ctx.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(ctx.l10n.setAction),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
