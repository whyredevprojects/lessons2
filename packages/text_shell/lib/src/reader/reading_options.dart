import 'package:app_core/app_core.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../text/text_shell_theme.dart';

/// The reader's options: text size, the app's look, then the rows the
/// app's layout and plugins add ([extra]). Pure: the values in, the changes
/// out. Every change applies at once to the page behind it, so there is no
/// sample text and no Done button.
class ReadingOptions extends StatelessWidget {
  const ReadingOptions({
    super.key,
    required this.fontScale,
    required this.onFontScale,
    required this.appearance,
    required this.onAppearance,
    this.extra = const [],
    this.minScale = 0.7,
    this.maxScale = 2.0,
    this.step = 0.1,
  });

  final double fontScale;
  final ValueChanged<double> onFontScale;
  final AppearanceMode appearance;
  final ValueChanged<AppearanceMode> onAppearance;

  /// Rows after the look, in order (the extensions' options).
  final List<Widget> extra;
  final double minScale;
  final double maxScale;
  final double step;

  /// The swatches' order: the device's choice first, then light to dark.
  static const _order = [
    AppearanceMode.system,
    AppearanceMode.light,
    AppearanceMode.paper,
    AppearanceMode.dark,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Round so repeated steps do not drift (1.0 + 0.1 + 0.1 ...).
    double stepped(double d) => ((fontScale + d) * 10).roundToDouble() / 10;
    final letter = theme.textTheme.titleMedium;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                key: const ValueKey('reading-smaller'),
                tooltip: context.l10n.smallerText,
                icon: Text('A', style: letter?.copyWith(fontSize: 15)),
                onPressed: fontScale - step < minScale - 1e-9
                    ? null
                    : () => onFontScale(stepped(-step)),
              ),
              SizedBox(
                width: 72,
                child: Text(
                  '${(fontScale * 100).round()}%',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              IconButton(
                key: const ValueKey('reading-larger'),
                tooltip: context.l10n.largerText,
                icon: Text('A', style: letter?.copyWith(fontSize: 24)),
                onPressed: fontScale + step > maxScale + 1e-9
                    ? null
                    : () => onFontScale(stepped(step)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final mode in _order)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: _AppearanceSwatch(
                    mode: mode,
                    selected: mode == appearance,
                    onTap: () => onAppearance(mode),
                  ),
                ),
            ],
          ),
          for (final row in extra) ...[const SizedBox(height: 8), row],
        ],
      ),
    );
  }
}

/// One look: a circle in its page colour with "Aa" in its text colour (Auto
/// is split light / dark), its name under it, ringed when chosen.
class _AppearanceSwatch extends StatelessWidget {
  const _AppearanceSwatch({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final AppearanceMode mode;
  final bool selected;
  final VoidCallback onTap;

  static String _name(AppLocalizations l10n, AppearanceMode mode) =>
      switch (mode) {
        AppearanceMode.system => l10n.themeAuto,
        AppearanceMode.light => l10n.themeLight,
        AppearanceMode.paper => l10n.themePaper,
        AppearanceMode.dark => l10n.themeDark,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (first, second) = switch (mode) {
      AppearanceMode.system => (TextShellPalette.light, TextShellPalette.dark),
      AppearanceMode.light => (TextShellPalette.light, null),
      AppearanceMode.paper => (TextShellPalette.paper, null),
      AppearanceMode.dark => (TextShellPalette.dark, null),
    };
    Color page(TextShellPalette p) => textShellTheme(p).colorScheme.surface;
    Color ink(TextShellPalette p) => textShellTheme(p).colorScheme.onSurface;
    final name = _name(context.l10n, mode);
    const size = 48.0;
    return Semantics(
      button: true,
      selected: selected,
      label: mode == AppearanceMode.system
          ? context.l10n.themeAutoDetail
          : context.l10n.themeNamed(name),
      // One node for the swatch, so it keeps its own tap.
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('appearance-${mode.name}'),
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? scheme.primary : scheme.outlineVariant,
                    width: selected ? 3 : 1,
                  ),
                  gradient: second == null
                      ? null
                      : LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            page(first),
                            page(first),
                            page(second),
                            page(second),
                          ],
                          stops: const [0, 0.5, 0.5, 1],
                        ),
                  color: second == null ? page(first) : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  'Aa',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: ink(first),
                    shadows: second == null
                        ? null
                        : [Shadow(color: page(first), blurRadius: 3)],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(name, style: theme.textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}

/// The toolbar's "Aa" button. On a phone it opens [optionsBuilder] in a
/// short bottom sheet with a near-clear barrier, so the text behind stays
/// visible as it changes; on a wide screen, in a popover under the button.
/// The sheet scrolls when the rows are taller than it (a short phone, large
/// text, a long subtitle).
class ReadingOptionsButton extends StatefulWidget {
  const ReadingOptionsButton({super.key, required this.optionsBuilder});

  /// Builds the options. It must watch the values itself: the sheet is its
  /// own route and does not rebuild with the page.
  final WidgetBuilder optionsBuilder;

  /// Narrower than this (the window, not the toolbar), options open as a
  /// bottom sheet.
  static const sheetBelowWidth = 600.0;

  /// The popover's width. A menu panel sizes to its widest child's
  /// intrinsic width, which for a row's subtitle is the whole subtitle on
  /// one line; a fixed width makes long subtitles wrap instead of pushing
  /// the panel (and its centred and trailing controls) off the screen.
  static const popoverWidth = 400.0;

  @override
  State<ReadingOptionsButton> createState() => _ReadingOptionsButtonState();
}

class _ReadingOptionsButtonState extends State<ReadingOptionsButton> {
  final _menu = MenuController();

  void _open() {
    if (MediaQuery.sizeOf(context).width <
        ReadingOptionsButton.sheetBelowWidth) {
      showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        showDragHandle: true,
        barrierColor: Colors.black.withValues(alpha: 0.04),
        constraints: const BoxConstraints(maxWidth: 640),
        builder: (context) =>
            SingleChildScrollView(child: widget.optionsBuilder(context)),
      );
    } else if (_menu.isOpen) {
      _menu.close();
    } else {
      _menu.open();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      controller: _menu,
      alignmentOffset: const Offset(0, 4),
      menuChildren: [
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: SizedBox(
            width: ReadingOptionsButton.popoverWidth,
            child: Builder(builder: widget.optionsBuilder),
          ),
        ),
      ],
      child: IconButton(
        key: const ValueKey('reader-options'),
        tooltip: context.l10n.readingOptions,
        icon: const Icon(Icons.text_fields),
        onPressed: _open,
      ),
    );
  }
}
