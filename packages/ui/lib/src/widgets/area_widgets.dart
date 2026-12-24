import 'package:data_models/data_models.dart';
import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../test_keys.dart';

/// Asks which area of the catalog to browse, in place of the home list:
/// shown until the listener has chosen one.
class AreaChooser extends StatelessWidget {
  const AreaChooser({
    super.key,
    required this.areas,
    required this.onSelected,
    this.header,
  });

  final List<ContentArea> areas;
  final ValueChanged<ContentArea> onSelected;

  /// Shown above the question.
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      key: TestKeys.areaChooser,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header != null) ...[header!, const SizedBox(height: 32)],
              Text(
                'Choose where to start',
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'You can switch at any time.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              for (final area in areas)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FilledButton.tonal(
                    key: TestKeys.chooserArea(area.id),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    onPressed: () => onSelected(area),
                    child: Text(area.title),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Names the [current] area; a tap opens a menu of all [areas].
class AreaSwitcher extends StatelessWidget {
  const AreaSwitcher({
    super.key,
    required this.areas,
    required this.current,
    required this.onSelected,
  });

  final List<ContentArea> areas;
  final ContentArea current;
  final ValueChanged<ContentArea> onSelected;

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [
      for (final area in areas)
        MenuItemButton(
          key: TestKeys.switcherArea(area.id),
          leadingIcon: Icon(
            Icons.check,
            color: area.id == current.id ? null : Colors.transparent,
          ),
          onPressed: () => onSelected(area),
          child: Text(area.title),
        ),
    ],
    builder: (context, menu, _) => OutlinedButton.icon(
      key: TestKeys.areaSwitcher,
      onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      icon: const Icon(Icons.arrow_drop_down),
      iconAlignment: IconAlignment.end,
      label: Text(current.title),
    ),
  );
}

const _previewAreas = [
  ContentArea(id: 'en', title: 'English'),
  ContentArea(id: 'yi', title: 'ייִדיש'),
];

@Preview(name: 'AreaChooser')
Widget previewAreaChooser() =>
    AreaChooser(areas: _previewAreas, onSelected: (_) {});

@Preview(name: 'AreaSwitcher')
Widget previewAreaSwitcher() => AreaSwitcher(
  areas: _previewAreas,
  current: _previewAreas.first,
  onSelected: (_) {},
);
