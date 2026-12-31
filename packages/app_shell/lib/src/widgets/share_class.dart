import 'package:data_models/data_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ui/ui.dart' show clockTime;
import 'package:url_launcher/url_launcher.dart';

import '../class_links.dart';
import '../library_config.dart';

/// What is sent of [lecture]: its title, whose it is, and the link on a line
/// of its own, where every app finds it.
String sharedText(Lecture lecture, ClassLinks links, AppLocalizations words) =>
    [
      lecture.title,
      ?lecture.subtitle,
      ?links.credit(words),
      '${links.of(lecture.id, words)}',
      // The marks are for our own screens; others may show them as boxes.
    ].join('\n').replaceAll(RegExp('[\u2066-\u2069]'), '');

/// "Share" on a class's page: straight to the device's own sharing. The class
/// is public already, so there is nothing to confirm.
class ShareClassButton extends ConsumerWidget {
  const ShareClassButton(this.lecture, {super.key});

  final Lecture lecture;

  Future<void> _share(BuildContext context, ClassLinks links) async {
    final words = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final text = sharedText(lecture, links, words);
    // Where an iPad's sheet points to.
    final box = context.findRenderObject() as RenderBox?;
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          subject: text.split('\n').first,
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
          mailToFallbackEnabled: false,
        ),
      );
    } on Object {
      // A browser that has no sharing: what is left is to copy it.
      String said;
      try {
        await Clipboard.setData(ClipboardData(text: text));
        said = words.linkCopied;
      } on PlatformException {
        said = ltr('${links.of(lecture.id, words)}');
      }
      messenger?.showSnackBar(SnackBar(content: Text(said)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final links = ref.watch(libraryConfigProvider).classLinks;
    if (links == null) return const SizedBox.shrink();
    return TextButton.icon(
      onPressed: () => _share(context, links),
      icon: Icon(Icons.adaptive.share, size: 20),
      label: Text(context.l10n.share),
    );
  }
}

/// For a class that a link is to and that isn't in the app, or not yet.
class OpenOnWebsiteButton extends StatelessWidget {
  const OpenOnWebsiteButton(this.page, {super.key});

  final Uri page;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    // A page inside the app: given to the device, the link would come back
    // here.
    onPressed: () => launchUrl(page, mode: LaunchMode.inAppWebView),
    icon: const Icon(Icons.open_in_browser),
    label: Text(context.l10n.openOnWebsite),
  );
}

/// At the top of a class that was opened by a link to a time in it. The
/// class's own Play goes on from where the listener stopped.
class PlayFromButton extends StatelessWidget {
  const PlayFromButton(this.at, {super.key, required this.onPressed});

  final Duration at;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: FilledButton.tonalIcon(
      onPressed: onPressed,
      icon: const Icon(Icons.play_arrow),
      label: Text(context.l10n.playFrom(clockTime(at))),
    ),
  );
}
