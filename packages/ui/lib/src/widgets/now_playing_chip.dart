import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../test_keys.dart';

/// "Now playing ↓": shown while a list that follows the class has stopped
/// following (scrolled by hand); tapping it goes back to where the class
/// is. [below] says where that is.
class NowPlayingChip extends StatelessWidget {
  const NowPlayingChip({super.key, required this.below, required this.onTap});

  final bool below;
  final VoidCallback onTap;

  @override
  // The chip's own node (its tap and focus), labelled for where it goes.
  Widget build(BuildContext context) => ActionChip(
    key: TestKeys.nowPlayingChip,
    onPressed: onTap,
    avatar: ExcludeSemantics(
      child: Icon(below ? Icons.arrow_downward : Icons.arrow_upward, size: 18),
    ),
    label: Semantics(
      label: context.l10n.backToNowPlaying,
      excludeSemantics: true,
      child: Text(context.l10n.nowPlaying),
    ),
    elevation: 2,
  );
}
