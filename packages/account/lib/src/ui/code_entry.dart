import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show TestKeys;

import '../account_api.dart';
import 'account_scaffold.dart';

/// Where the code from an email is typed.
class CodeEntry extends StatefulWidget {
  const CodeEntry({
    super.key,
    required this.email,
    required this.sentAt,
    required this.onCode,
    required this.onSendAgain,
    this.onChangeEmail,
    this.action,
    this.help,
    this.danger = false,
  });

  final String email;
  final DateTime sentAt;

  /// Uses the code; throws an [AccountError] for one that doesn't do.
  final Future<void> Function(String code) onCode;
  final Future<void> Function() onSendAgain;
  final VoidCallback? onChangeEmail;

  /// What the button says that the code does, in place of "Continue".
  final String? action;
  final bool danger;

  /// In place of where else the email can be read.
  final String? help;

  @override
  State<CodeEntry> createState() => _CodeEntryState();
}

class _CodeEntryState extends State<CodeEntry> {
  static const _between = Duration(seconds: 30);

  final _code = TextEditingController();
  final _focus = FocusNode();
  final _newCode = FocusNode();
  late DateTime _sentAt = widget.sentAt;
  Timer? _tick;
  String? _error;
  var _checking = false;
  var _sending = false;
  var _sentAgain = false;

  /// Whether the code is used up, and only a new one will do.
  var _dead = false;

  @override
  void initState() {
    super.initState();
    _countDown();
  }

  @override
  void dispose() {
    _tick?.cancel();
    _code.dispose();
    _focus.dispose();
    _newCode.dispose();
    super.dispose();
  }

  int get _secondsLeft {
    final left = _between - DateTime.now().difference(_sentAt);
    // A clock that was set back must not hold it up.
    return left.inSeconds.clamp(0, _between.inSeconds);
  }

  void _countDown() {
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (tick) {
      setState(() {});
      if (_secondsLeft == 0) {
        tick.cancel();
        _say(context.l10n.accountSendAgain);
      }
    });
  }

  void _say(String text) => unawaited(
    SemanticsService.sendAnnouncement(
      View.of(context),
      text,
      Directionality.of(context),
    ),
  );

  Future<void> _check() async {
    if (_checking || _dead) return;
    if (_code.text.length != 6) {
      focusAgain(_focus);
      return;
    }
    setState(() {
      _checking = true;
      _error = null;
      _sentAgain = false;
    });
    try {
      await widget.onCode(_code.text);
      if (mounted) setState(() => _checking = false);
    } on Object catch (e) {
      if (!mounted) return;
      final code = e is AccountError ? e.code : null;
      setState(() {
        _checking = false;
        _error = errorWords(e, context.l10n);
        _dead = code == 'code_locked' || code == 'code_expired';
      });
      if (_dead) {
        _newCode.requestFocus();
      } else {
        _code.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _code.text.length,
        );
        focusAgain(_focus);
      }
    }
  }

  Future<void> _sendAgain() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.onSendAgain();
      if (!mounted) return;
      setState(() {
        _sentAt = DateTime.now();
        _sentAgain = !_dead;
        if (_dead) _code.clear();
        _dead = false;
      });
      _countDown();
      focusAgain(_focus);
    } on Object catch (e) {
      if (mounted) setState(() => _error = errorWords(e, context.l10n));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final theme = Theme.of(context);
    final wait = _secondsLeft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(words.accountCodeSentTo),
        const SizedBox(height: 4),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(ltr(widget.email), style: theme.textTheme.titleMedium),
            if (widget.onChangeEmail case final change?)
              TextButton(
                onPressed: _checking ? null : change,
                child: Text(words.accountChangeEmail),
              ),
          ],
        ),
        const SizedBox(height: 16),
        AutofillGroup(
          child: TextField(
            key: TestKeys.accountCode,
            controller: _code,
            focusNode: _focus,
            autofocus: true,
            enabled: !_checking && !_dead,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 6),
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: const [_SixDigits()],
            // So that the button under it is above the keyboard too.
            scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
            decoration: InputDecoration(
              labelText: words.accountCode,
              error: switch (_error) {
                final error? => ErrorNote(error),
                null => null,
              },
              border: const OutlineInputBorder(),
            ),
            onChanged: (text) {
              if (text.length == 6) unawaited(_check());
            },
            onSubmitted: (_) => unawaited(_check()),
          ),
        ),
        const SizedBox(height: 12),
        if (_dead)
          FilledButton(
            focusNode: _newCode,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _sending ? null : () => unawaited(_sendAgain()),
            child: Text(
              _sending ? words.accountSending : words.accountSendNewCode,
            ),
          )
        else ...[
          BusyButton(
            label: widget.action ?? words.accountContinue,
            color: widget.danger ? theme.colorScheme.error : null,
            busyLabel: words.accountChecking,
            busy: _checking,
            onPressed: () => unawaited(_check()),
          ),
          const SizedBox(height: 16),
          if (_sentAgain)
            Semantics(
              liveRegion: true,
              child: Text(
                words.accountSentAgain,
                style: TextStyle(color: theme.colorScheme.primary),
              ),
            ),
          Text(
            widget.help ?? words.accountCodeHelp,
            style: theme.textTheme.bodySmall,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: wait > 0 || _sending || _checking
                  ? null
                  : () => unawaited(_sendAgain()),
              child: Text(
                _sending
                    ? words.accountSending
                    : wait > 0
                    ? words.accountSendAgainIn(wait)
                    : words.accountSendAgain,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Keeps the digits of what is typed or pasted ("Your code is 123 456").
class _SixDigits extends TextInputFormatter {
  const _SixDigits();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp('[^0-9]'), '');
    if (digits.length > 6) digits = digits.substring(0, 6);
    if (digits == newValue.text) return newValue;
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}
