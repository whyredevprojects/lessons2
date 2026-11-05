import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';

import '../test_keys.dart';

class ContentLoadingIndicator extends StatelessWidget {
  const ContentLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      key: TestKeys.contentLoading,
      child: CircularProgressIndicator(),
    );
  }
}

@Preview(name: 'ContentLoadingIndicator')
Widget previewContentLoadingIndicator() => const ContentLoadingIndicator();
