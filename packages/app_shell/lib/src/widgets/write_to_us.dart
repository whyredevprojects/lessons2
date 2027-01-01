import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../library_config.dart';

/// Starts an email to [address] about [subject]. The address is in the
/// [label]; a device with no email app gets it copied instead.
class EmailButton extends StatefulWidget {
  const EmailButton({
    super.key,
    required this.address,
    required this.subject,
    required this.label,
  });

  final String address;

  /// In English always, so that whoever reads the emails can sort them by it.
  final String subject;

  final String Function(String address) label;

  @override
  State<EmailButton> createState() => _EmailButtonState();
}

class _EmailButtonState extends State<EmailButton> {
  bool _copied = false;

  Future<void> _write() async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri(
          scheme: 'mailto',
          path: widget.address,
          // Not queryParameters: it writes a space as a plus sign.
          query: 'subject=${Uri.encodeComponent(widget.subject)}',
        ),
      );
    } on PlatformException {
      // No email app.
    }
    if (opened) return;
    try {
      await Clipboard.setData(ClipboardData(text: widget.address));
    } on PlatformException {
      return;
    }
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TextButton(
        onPressed: _write,
        child: Text(widget.label(ltr(widget.address))),
      ),
      if (_copied)
        Semantics(
          liveRegion: true,
          child: Text(
            context.l10n.emailCopied,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
    ],
  );
}

/// For a listener who used up what AI does for one person: whether they would
/// pay for more, to learn if it is worth building. Nothing in an app without a
/// [LibraryConfig.contact].
///
/// Nothing is sold, priced or linked to here, and it has to stay so: the stores
/// don't let an app lead to a way of paying outside their own.
class MoreAiInterest extends ConsumerWidget {
  const MoreAiInterest({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final address = ref.watch(libraryConfigProvider).contact;
    if (address == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.moreAiTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(
            context.l10n.moreAiDetail,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          EmailButton(
            address: address,
            subject: 'More AI',
            label: context.l10n.moreAiWrite,
          ),
        ],
      ),
    );
  }
}
