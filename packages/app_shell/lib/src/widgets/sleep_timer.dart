import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

/// The lengths offered, in minutes.
const sleepTimerMinutes = [10, 15, 30, 45, 60];

/// What a running timer can be given more of.
const _addMinutes = 10;

final _sleepTimerProvider = playbackProvider.select((s) => s.sleepTimer);

/// Opens the sleep timer's choices.
Future<void> showSleepTimer(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => const _SleepTimerSheet(),
);

/// On a class's page, under its player: opens the sleep timer, and says what
/// is left of one that runs. [enabled] while the page's class is the one
/// loaded, like the rest of what acts on playback.
class SleepTimerButton extends ConsumerWidget {
  const SleepTimerButton({super.key, required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final running = enabled && ref.watch(_sleepTimerProvider) != null;
    return TextButton.icon(
      key: TestKeys.sleepTimerButton,
      onPressed: enabled ? () => showSleepTimer(context) : null,
      icon: Icon(running ? Icons.bedtime : Icons.bedtime_outlined, size: 20),
      label: running ? const _Remaining() : Text(context.l10n.sleepTimer),
    );
  }
}

/// Under the mini player while a sleep timer runs: what is left of it.
class SleepTimerBar extends ConsumerWidget {
  const SleepTimerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(_sleepTimerProvider) == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      child: InkWell(
        key: TestKeys.sleepTimerBar,
        onTap: () => showSleepTimer(context),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              spacing: 8,
              children: [
                Icon(Icons.bedtime, size: 18, color: color),
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: theme.textTheme.labelLarge?.copyWith(color: color),
                    child: const _Remaining(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The running timer in words. It counts down by itself: nothing else
/// rebuilds it while playback is paused.
class _Remaining extends ConsumerStatefulWidget {
  const _Remaining();

  @override
  ConsumerState<_Remaining> createState() => _RemainingState();
}

class _RemainingState extends ConsumerState<_Remaining> {
  Timer? _tick;

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _tick?.cancel();
    switch (ref.watch(_sleepTimerProvider)) {
      case null:
        return const SizedBox.shrink();
      case SleepAtClassEnd():
        return Text(context.l10n.sleepTimerAtClassEnd);
      case final SleepAt timer:
        // In its last minute there is nothing more to count.
        if (timer.minutesLeft > 1) {
          _tick = Timer(timer.untilNextMinute, () => setState(() {}));
        }
        return Text(context.l10n.sleepTimerLeft(timer.minutesLeft));
    }
  }
}

class _SleepTimerSheet extends ConsumerWidget {
  const _SleepTimerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final notifier = ref.read(playbackProvider.notifier);
    final timer = ref.watch(_sleepTimerProvider);

    Widget choice(
      Key key,
      String label,
      VoidCallback choose, {
      IconData? icon,
      bool selected = false,
    }) => ListTile(
      key: key,
      leading: icon == null ? const SizedBox(width: 24) : Icon(icon),
      title: Text(label),
      selected: selected,
      trailing: selected ? const Icon(Icons.check) : null,
      onTap: () {
        choose();
        Navigator.of(context).pop();
      },
    );

    return SingleChildScrollView(
      key: TestKeys.sleepTimerSheet,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: Text(l10n.sleepTimer, style: theme.textTheme.titleLarge),
            subtitle: timer == null
                ? Text(l10n.sleepTimerDetail)
                : const _Remaining(),
          ),
          if (timer != null) ...[
            choice(
              TestKeys.sleepTimerOff,
              l10n.sleepTimerOff,
              notifier.cancelSleepTimer,
              icon: Icons.timer_off_outlined,
            ),
            if (timer is SleepAt)
              choice(
                TestKeys.sleepTimerAdd,
                l10n.sleepAddMinutes(_addMinutes),
                () => notifier.extendSleepTimer(
                  const Duration(minutes: _addMinutes),
                ),
                icon: Icons.add,
              ),
            const Divider(),
          ],
          choice(
            TestKeys.sleepAtClassEnd,
            l10n.sleepAtClassEnd,
            notifier.sleepAtClassEnd,
            selected: timer is SleepAtClassEnd,
          ),
          for (final minutes in sleepTimerMinutes)
            choice(
              TestKeys.sleepAfter(minutes),
              l10n.sleepAfterMinutes(minutes),
              () => notifier.sleepAfter(Duration(minutes: minutes)),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
