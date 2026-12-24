import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../plugin/lecture_page_plugin.dart';

/// The buttons an app's plugins put under a class's player.
class LectureLinks extends StatelessWidget {
  const LectureLinks(this.links, {super.key});

  final List<LectureLink> links;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        for (final link in links)
          OutlinedButton.icon(
            onPressed: () {
              link.onOpen?.call();
              context.push(link.location);
            },
            icon: Icon(link.icon),
            label: Text(link.label),
          ),
      ],
    ),
  );
}
