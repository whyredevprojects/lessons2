import 'package:material_ui/material_ui.dart';

/// Sets the rows of an app's long lists apart ([ListRow]): a line between
/// them, and lines of one title closer together than two rows are. Registered
/// in the `ThemeData` of an app that wants it; without it rows are plain
/// [ListTile]s.
class ListRowTheme extends ThemeExtension<ListRowTheme> {
  const ListRowTheme({required this.line});

  /// Stronger than `outlineVariant`, which on a page is too faint to part
  /// rows by, and weaker than a control's outline.
  ListRowTheme.of(ColorScheme scheme)
    : line = Color.lerp(scheme.surface, scheme.outline, 0.6)!;

  final Color line;

  static ListRowTheme? maybeOf(BuildContext context) =>
      Theme.of(context).extension<ListRowTheme>();

  @override
  ListRowTheme copyWith({Color? line}) => ListRowTheme(line: line ?? this.line);

  @override
  ListRowTheme lerp(ListRowTheme? other, double t) => other == null
      ? this
      : ListRowTheme(line: Color.lerp(line, other.line, t)!);
}

/// A row of a list, with a line under it unless it is the [last]: as the app's
/// [ListRowTheme] has it, and just [child] in an app without one.
///
/// It goes outside a `Pickable`, so that the lines stay where they are while
/// the list is picked from.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.last,
    this.inset = 16,
    required this.child,
  });

  /// Whether nothing of the same list follows it.
  final bool last;

  /// How far the line is from either side.
  final double inset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rows = ListRowTheme.maybeOf(context);
    if (rows == null) return child;
    final theme = Theme.of(context);
    return CustomPaint(
      // Behind the row, so that what a row has at its bottom edge (how far a
      // class was heard) covers the line.
      painter: last ? null : _Line(rows.line, inset),
      child: ListTileTheme.merge(
        minVerticalPadding: 12,
        titleTextStyle: theme.textTheme.bodyLarge?.copyWith(
          height: 1.3,
          letterSpacing: 0.15,
          color: theme.colorScheme.onSurface,
        ),
        child: child,
      ),
    );
  }
}

class _Line extends CustomPainter {
  const _Line(this.color, this.inset);

  final Color color;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Rect.fromLTRB(inset, size.height - 1, size.width - inset, size.height),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_Line old) => old.color != color || old.inset != inset;
}
