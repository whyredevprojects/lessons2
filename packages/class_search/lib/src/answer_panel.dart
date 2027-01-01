import 'package:app_shell/app_shell.dart' show MoreAiInterest;
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'answer_source.dart';
import 'play_moment.dart';
import 'share_answer.dart';

/// How answers stand, asked once while the search is open and again when
/// somebody signs in or out.
final answersNowProvider = FutureProvider.autoDispose<AnswersNow?>(
  (ref) async => ref.watch(classAnswersProvider)?.now(),
);

/// "Answer with AI" for [question], and the answer. Nothing is shown where
/// there are no answers to be had, and nothing is asked without a tap. A
/// question that was answered for this listener before has its answer here at
/// once.
class AnswerPanel extends ConsumerStatefulWidget {
  const AnswerPanel(
    this.question, {
    required this.onSaved,
    required this.onReported,
    required this.onLink,
    this.saved,
    super.key,
  });

  final String question;
  final SavedAnswer? saved;
  final ValueChanged<SavedAnswer> onSaved;

  /// The [SavedAnswer.id] of the one that was reported.
  final ValueChanged<int> onReported;

  /// The [SavedAnswer.id] of the one that was made public, or with null taken
  /// down.
  final void Function(int id, Uri? link) onLink;

  @override
  ConsumerState<AnswerPanel> createState() => _AnswerPanelState();
}

class _AnswerPanelState extends ConsumerState<AnswerPanel> {
  /// Written while this is open; before [AnswerPanel.saved].
  ClassAnswer? _answer;
  AnswerRefusal? _refusal;
  bool _busy = false;

  /// Whether a report of the answer got there; null before one.
  bool? _reported;

  /// Whether the one that was reported had a public page.
  bool _wasPublic = false;

  Future<void> _ask(ClassAnswers answers) async {
    setState(() {
      _busy = true;
      _refusal = null;
    });
    ClassAnswer? answer;
    AnswerRefusal? refusal;
    try {
      answer = await answers.ask(widget.question);
    } on AnswerRefused catch (e) {
      refusal = e.why;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      // Asked again, and this time there is nothing: what they have stays.
      if (widget.saved != null && (answer?.paragraphs.isEmpty ?? false)) {
        refusal = AnswerRefusal.failed;
      } else if (answer != null) {
        _answer = answer;
        _reported = null;
      }
      _refusal = refusal;
    });
    if (answer case ClassAnswer(saved: (:final id, :final at)) && final a) {
      widget.onSaved(
        SavedAnswer(
          id: id,
          at: at,
          question: a.question ?? widget.question,
          answer: a,
        ),
      );
    }
    ref.invalidate(answersNowProvider);
  }

  Future<void> _report(ClassAnswers answers, String key) async {
    final had = (_answer ?? widget.saved?.answer)?.link != null;
    final ok = await answers.report(widget.question, key);
    if (!mounted) return;
    setState(() {
      _reported = ok;
      _wasPublic = ok && had;
      if (ok) _answer = _answer?.linked(null);
    });
    if (ok) {
      if (widget.saved?.id case final id?) widget.onReported(id);
    }
  }

  void _linked(int id, Uri? link) {
    if (!mounted) return;
    setState(() {
      if (_answer?.saved?.id == id) _answer = _answer!.linked(link);
    });
    widget.onLink(id, link);
  }

  @override
  Widget build(BuildContext context) {
    // Signed in since: what was refused before says nothing now.
    ref.listen(classAnswersProvider, (_, _) => setState(() => _refusal = null));
    final answers = ref.watch(classAnswersProvider);
    final now = ref.watch(answersNowProvider).value;
    final answer = _answer ?? widget.saved?.answer;
    if (answers == null || (now == null && answer == null)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: answer != null
            ? _written(answers, answer, now)
            : _offer(answers, now!),
      ),
    );
  }

  /// With the hour: the server's day ends at midnight UTC, which is the evening
  /// of the same day in America.
  String _when(DateTime at) {
    final words = MaterialLocalizations.of(context);
    final hour = words.formatTimeOfDay(
      TimeOfDay.fromDateTime(at),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return '${words.formatMediumDate(at)}, $hour';
  }

  Future<void> _open(Uri page) async {
    try {
      await launchUrl(page, mode: LaunchMode.externalApplication);
    } on PlatformException {
      // No browser: the address is on the button.
    }
  }

  List<Widget> _offer(ClassAnswers answers, AnswersNow now) {
    final words = context.l10n;
    final refusal = _refusal ?? now.why;
    if (refusal?.back(DateTime.now()) case final back?) {
      final said = switch (refusal) {
        AnswerRefusal.month => words.answerMonthUsedUp,
        AnswerRefusal.userMonth => words.answerYourMonthUsedUp,
        AnswerRefusal.userDay => words.answerYourDayUsedUp,
        _ => words.answerDayUsedUp,
      };
      // No request for money here: the stores allow it only to registered
      // nonprofits (chassidus_archive's store/play-answers.md).
      final theirs =
          refusal == AnswerRefusal.userDay ||
          refusal == AnswerRefusal.userMonth;
      return [
        _Note('$said ${words.answerBack(_when(back.toLocal()))}'),
        if (answers.ownAi case final page?) ...[
          _Note(words.answerOwnAi),
          TextButton(
            onPressed: () => _open(page),
            child: Text(words.answerOwnAiHow(ltr('${page.host}${page.path}'))),
          ),
        ],
        if (theirs) const MoreAiInterest(),
      ];
    }
    if (!now.signedIn || refusal == AnswerRefusal.signIn) {
      return [
        OutlinedButton.icon(
          icon: const Icon(Icons.auto_awesome_outlined),
          label: Text(words.answerSignIn),
          onPressed: () => answers.signIn(context),
        ),
      ];
    }
    return [
      _askButton(answers, now, words.answerAsk),
      // Said before the tap that sends it, as the App Store asks.
      _Note(words.answerSent),
      _Note(words.answerSaved),
      if (refusal != null)
        _Note(
          refusal == AnswerRefusal.short
              ? words.answerShort
              : words.answerFailed,
        ),
    ];
  }

  Widget _askButton(ClassAnswers answers, AnswersNow now, String label) {
    final words = context.l10n;
    return Wrap(
      spacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton.icon(
          icon: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.auto_awesome_outlined),
          label: Text(_busy ? words.answerBusy : label),
          onPressed: _busy ? null : () => _ask(answers),
        ),
        if (now.leftToday case final left? when !_busy)
          _Note(words.answerLeft(left)),
      ],
    );
  }

  List<Widget> _written(
    ClassAnswers answers,
    ClassAnswer answer,
    AnswersNow? now,
  ) {
    final words = context.l10n;
    final dates = MaterialLocalizations.of(context);
    final before = _answer == null ? widget.saved : null;
    if (answer.paragraphs.isEmpty) return [_Note(words.answerNone)];
    final sources = {for (final s in answer.sources) s.number: s};
    final reported = _reported ?? before?.reported ?? false;
    return [
      if (before case SavedAnswer(:final at))
        Semantics(
          liveRegion: true,
          child: _Note(
            answer.link == null
                ? words.answerFrom(
                    dates.formatShortMonthDay(at),
                    dates.formatShortMonthDay(at.add(SavedAnswer.kept)),
                  )
                : words.answerFromPublic(dates.formatShortMonthDay(at)),
          ),
        ),
      // Over the words: under them, or under the classes, nobody saw it.
      if ((answer.saved?.id ?? before?.id, reported) case (final id?, false))
        ShareAnswer(
          question: before?.question ?? answer.question ?? widget.question,
          link: answer.link,
          share: () => answers.share(id),
          unshare: () => answers.unshare(id),
          onLink: (link) => _linked(id, link),
        ),
      _Note(words.answerNote),
      Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final p in answer.paragraphs) _paragraph(p, sources)],
        ),
      ),
      for (final s in answer.sources)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Text(
            '${s.number}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          title: Text(directed(s.title)),
          subtitle: Text(
            joinIsolated([
              ltr(clockTime(s.at)),
              ?s.moment?.lecture.title,
              ?s.moment?.lecture.subtitle,
            ]),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: _play(s),
        ),
      // Google Play asks for a way to report what AI wrote, inside the app.
      if (reported) ...[
        _Note(words.answerReported),
        if (_wasPublic) _Note(words.answerReportedLink),
        if (now case AnswersNow(signedIn: true, why: null))
          _askButton(answers, now, words.answerAgain),
        if (_refusal != null) _Note(words.answerFailed),
      ] else if (answer.key case final key?) ...[
        _Note(words.answerOff(ltr(answers.contact))),
        TextButton.icon(
          icon: const Icon(Icons.flag_outlined),
          label: Text(words.answerReport),
          onPressed: () => _report(answers, key),
        ),
        if (_reported == false) _Note(words.answerReportFailed),
      ],
      const Divider(),
    ];
  }

  VoidCallback? _play(AnswerSource? source) => switch (source?.moment) {
    final moment? => () => playMoment(context, ref, moment),
    null => null,
  };

  Widget _paragraph(List<AnswerPiece> pieces, Map<int, AnswerSource> sources) {
    final hebrew = startsInHebrew(pieces.map((p) => p.text).join());
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text.rich(
        TextSpan(
          children: [
            for (final (:text, :source) in pieces)
              source == null
                  ? TextSpan(text: text)
                  : WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: _number(source, sources[source]),
                    ),
          ],
        ),
        textDirection: hebrew ? TextDirection.rtl : TextDirection.ltr,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }

  Widget _number(int number, AnswerSource? source) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: context.l10n.answerSource(
        number,
        clockTime(source?.at ?? Duration.zero),
      ),
      onTap: _play(source),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _play(source),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$number',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}
