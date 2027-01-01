import 'package:flutter/services.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// What is said of a thing that is shared, where it isn't an answer.
final class ShareWords {
  const ShareWords({
    required this.share,
    required this.question,
    required this.details,
    required this.public,
    required this.takeDownQuestion,
    required this.takeDownDetail,
  });

  final String share;
  final String question;
  final List<String> details;
  final String public;
  final String takeDownQuestion;
  final String takeDownDetail;
}

/// "Share" under the listener's own answer. A link is for anybody who has it,
/// so making one is confirmed first, with the question in full: it may say
/// more about somebody than they mean to tell.
class ShareAnswer extends StatelessWidget {
  const ShareAnswer({
    required this.question,
    required this.link,
    required this.share,
    required this.unshare,
    required this.onLink,
    this.words,
    super.key,
  }) : _row = false;

  /// A button in the list of recent questions. Taking down is left to the
  /// answer itself.
  const ShareAnswer.row({
    required this.question,
    required this.link,
    required this.share,
    required this.onLink,
    super.key,
  }) : _row = true,
       words = null,
       unshare = _never;

  static Future<bool> _never() async => false;

  final bool _row;

  /// Null for those of an answer.
  final ShareWords? words;

  final String question;

  /// Of its public page; null while there is none.
  final Uri? link;

  /// Makes the page; null when that failed.
  final Future<Uri?> Function() share;

  /// Takes it down; false when that failed.
  final Future<bool> Function() unshare;
  final ValueChanged<Uri?> onLink;

  Future<void> _share(BuildContext context) async {
    var link = this.link;
    if (link == null) {
      final words = context.l10n;
      await showDialog<void>(
        context: context,
        builder: (_) => _Confirm(
          title: this.words?.question ?? words.shareQuestion,
          question: question,
          details:
              this.words?.details ?? [words.shareDetail, words.sharePrivate],
          action: words.shareCreate,
          failed: words.shareFailed,
          act: () async {
            link = await share();
            return link != null;
          },
        ),
      );
      if (link == null) return;
      onLink(link);
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _LinkDialog(question, link!),
    );
  }

  Future<void> _takeDown(BuildContext context) async {
    final words = context.l10n;
    var done = false;
    await showDialog<void>(
      context: context,
      builder: (_) => _Confirm(
        title: this.words?.takeDownQuestion ?? words.shareTakeDownQuestion,
        details: [this.words?.takeDownDetail ?? words.shareTakeDownDetail],
        action: words.shareTakeDown,
        failed: words.shareTakeDownFailed,
        act: () async => done = await unshare(),
      ),
    );
    if (done) onLink(null);
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    if (_row) {
      return IconButton(
        tooltip: words.historyShare(isolated(question)),
        icon: Icon(Icons.adaptive.share),
        onPressed: () => _share(context),
      );
    }
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        spacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            icon: Icon(Icons.adaptive.share),
            label: Text(this.words?.share ?? words.shareAnswer),
            onPressed: () => _share(context),
          ),
          if (link != null) ...[
            Text(
              this.words?.public ?? words.sharePublic,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            TextButton(
              onPressed: () => _takeDown(context),
              child: Text(words.shareTakeDown),
            ),
          ],
        ],
      ),
    );
  }
}

/// Closes once [act] is done, and stays open while it isn't.
class _Confirm extends StatefulWidget {
  const _Confirm({
    required this.title,
    required this.details,
    required this.action,
    required this.failed,
    required this.act,
    this.question,
  });

  final String title;
  final String? question;
  final List<String> details;
  final String action;
  final String failed;
  final Future<bool> Function() act;

  @override
  State<_Confirm> createState() => _ConfirmState();
}

class _ConfirmState extends State<_Confirm> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _act() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    final ok = await widget.act();
    if (!mounted) return;
    if (ok) return Navigator.of(context).pop();
    setState(() {
      _busy = false;
      _failed = true;
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // What is under way would go on with nobody told.
    canPop: !_busy,
    child: AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          if (widget.question case final question?)
            Text(
              directed(question),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          for (final detail in widget.details) Text(detail),
          if (_failed)
            Semantics(
              liveRegion: true,
              child: Text(
                widget.failed,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _act,
          child: Text(widget.action),
        ),
      ],
    ),
  );
}

/// The link, to copy or to pass on with the device's own sharing.
class _LinkDialog extends StatefulWidget {
  const _LinkDialog(this.question, this.link);

  final String question;
  final Uri link;

  @override
  State<_LinkDialog> createState() => _LinkDialogState();
}

class _LinkDialogState extends State<_LinkDialog> {
  bool _copied = false;

  Future<void> _copy() async {
    try {
      await Clipboard.setData(ClipboardData(text: '${widget.link}'));
    } on PlatformException {
      return; // The link is there to be selected.
    }
    if (mounted) setState(() => _copied = true);
  }

  Future<void> _pass(BuildContext button) async {
    // Where an iPad's sheet points to.
    final box = button.findRenderObject() as RenderBox?;
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: '${widget.question}\n${widget.link}',
          subject: widget.question,
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
          mailToFallbackEnabled: false,
        ),
      );
    } on Object {
      // A browser that has no sharing: what is left is to copy it.
      await _copy();
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(words.shareReady),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          SelectableText('${widget.link}', textDirection: TextDirection.ltr),
          if (_copied)
            Semantics(liveRegion: true, child: Text(words.shareCopied)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(words.close),
        ),
        TextButton(onPressed: _copy, child: Text(words.shareCopy)),
        Builder(
          builder: (button) => FilledButton(
            onPressed: () => _pass(button),
            child: Text(words.share),
          ),
        ),
      ],
    );
  }
}
