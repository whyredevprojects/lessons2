import 'package:app_core/app_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// A player that only records [restoreLast] into [log].
class _Playback extends PlaybackNotifier {
  _Playback(this.log);
  final List<String> log;

  @override
  PlaybackState build() => const PlaybackState();

  @override
  Future<void> restoreLast() async => log.add('restoreLast');
}

/// A controller that records being built and disposed into [log].
class _Controller extends AutoDownloadController {
  _Controller(this.log);
  final List<String> log;

  @override
  Set<String> build() {
    log.add('controller:build');
    ref.onDispose(() => log.add('controller:dispose'));
    return const {};
  }
}

void main() {
  late List<String> log;
  late ProviderContainer container;

  setUp(() {
    log = [];
    container = ProviderContainer(
      overrides: [
        playbackProvider.overrideWith(() => _Playback(log)),
        autoDownloadControllerProvider.overrideWith(() => _Controller(log)),
      ],
    );
  });

  tearDown(() => container.dispose());

  Future<void> pumpHost(
    WidgetTester tester, {
    Widget child = const SizedBox(),
    void Function(WidgetRef ref)? beforeRestore,
  }) => tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: PlaybackSessionHost(beforeRestore: beforeRestore, child: child),
    ),
  );

  testWidgets('renders its child', (tester) async {
    await pumpHost(
      tester,
      child: const Text('shell', textDirection: TextDirection.ltr),
    );
    expect(find.text('shell'), findsOneWidget);
  });

  testWidgets('restores the last class once, after the first frame, '
      'with beforeRestore just before it', (tester) async {
    await pumpHost(tester, beforeRestore: (_) => log.add('beforeRestore'));
    expect(log, ['controller:build', 'beforeRestore', 'restoreLast']);

    // Rebuilds and later frames don't restore again.
    await pumpHost(tester, beforeRestore: (_) => log.add('beforeRestore'));
    await tester.pump();
    expect(log.where((e) => e == 'restoreLast'), hasLength(1));
    expect(log.where((e) => e == 'beforeRestore'), hasLength(1));
  });

  testWidgets('beforeRestore can read providers through its ref', (
    tester,
  ) async {
    PlaybackState? seen;
    await pumpHost(
      tester,
      beforeRestore: (ref) => seen = ref.read(playbackProvider),
    );
    expect(seen, const PlaybackState());
  });

  testWidgets('keeps the auto-download controller alive while mounted', (
    tester,
  ) async {
    await pumpHost(tester);
    await tester.pump(const Duration(minutes: 5));
    await pumpHost(tester); // rebuild
    await tester.pump();

    expect(log.where((e) => e == 'controller:build'), hasLength(1));
    expect(log, isNot(contains('controller:dispose')));
    expect(container.exists(autoDownloadControllerProvider), isTrue);
  });
}
