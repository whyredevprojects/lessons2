import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Calls [onHeld] when [child] is pressed and held, without letting go,
/// for [holdFor]: a hidden gesture, so it shows nothing while held and adds
/// nothing to the semantics tree.
///
/// The press is claimed as a long press after [claimAfter], so a quick tap
/// still reaches [child] (a switch still toggles), and a press held past
/// [claimAfter] never also taps it. Letting go, the press being taken by
/// another gesture (a scroll), or this widget leaving the tree before
/// [holdFor] cancels it.
class SecretHold extends StatefulWidget {
  const SecretHold({
    super.key,
    required this.onHeld,
    required this.child,
    this.claimAfter = const Duration(seconds: 1),
    this.holdFor = const Duration(seconds: 20),
  }) : assert(claimAfter <= holdFor);

  final VoidCallback onHeld;
  final Widget child;

  /// How long a press lasts before it is a long press, not a tap.
  final Duration claimAfter;

  /// How long the press must last in all, from touching down.
  final Duration holdFor;

  @override
  State<SecretHold> createState() => _SecretHoldState();
}

class _SecretHoldState extends State<SecretHold> {
  Timer? _timer;

  void _start(LongPressStartDetails _) {
    _timer?.cancel();
    _timer = Timer(widget.holdFor - widget.claimAfter, () {
      _timer = null;
      if (mounted) widget.onHeld();
    });
  }

  void _cancel() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    excludeFromSemantics: true,
    behavior: HitTestBehavior.deferToChild,
    gestures: {
      LongPressGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
            () => LongPressGestureRecognizer(
              duration: widget.claimAfter,
              debugOwner: this,
            ),
            (r) => r
              ..onLongPressStart = _start
              ..onLongPressEnd = ((_) => _cancel())
              ..onLongPressCancel = _cancel,
          ),
    },
    child: widget.child,
  );
}
