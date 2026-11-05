import 'package:material_ui/material_ui.dart';

enum ScreenSize { compact, medium, expanded }

ScreenSize screenSizeOf(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < 600) return ScreenSize.compact;
  if (width < 840) return ScreenSize.medium;
  return ScreenSize.expanded;
}

double horizontalPaddingFor(ScreenSize size) => switch (size) {
  ScreenSize.compact => 16.0,
  ScreenSize.medium => 24.0,
  ScreenSize.expanded => 32.0,
};

int gridColumnsFor(ScreenSize size) => switch (size) {
  ScreenSize.compact => 1,
  ScreenSize.medium => 2,
  ScreenSize.expanded => 3,
};

class ContentConstraint extends StatelessWidget {
  final Widget child;

  const ContentConstraint({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (screenSizeOf(context) != ScreenSize.expanded) return child;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: child,
      ),
    );
  }
}
