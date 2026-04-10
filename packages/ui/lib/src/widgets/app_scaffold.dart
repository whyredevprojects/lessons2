import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';

class AppScaffold extends StatelessWidget {
  final Widget body;
  final List<NavigationCrumb> breadcrumbs;
  final int currentNavIndex;
  final ValueChanged<int> onNavIndexChanged;
  final void Function(int index)? onBreadcrumbTapped;
  final Widget? bottomBar;

  const AppScaffold({
    super.key,
    required this.body,
    this.breadcrumbs = const [],
    required this.currentNavIndex,
    required this.onNavIndexChanged,
    this.onBreadcrumbTapped,
    this.bottomBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: breadcrumbs.isEmpty ? const Text('Lectures') : null,
        bottom:
            breadcrumbs.isNotEmpty
                ? PreferredSize(
                  preferredSize: const Size.fromHeight(40),
                  child: _BreadcrumbBar(
                    breadcrumbs: breadcrumbs,
                    onTapped: onBreadcrumbTapped,
                  ),
                )
                : null,
      ),
      body: Column(
        children: [Expanded(child: body), if (bottomBar != null) bottomBar!],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentNavIndex,
        onDestinationSelected: onNavIndexChanged,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}

class _BreadcrumbBar extends StatelessWidget {
  final List<NavigationCrumb> breadcrumbs;
  final void Function(int index)? onTapped;

  const _BreadcrumbBar({required this.breadcrumbs, this.onTapped});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: breadcrumbs.length,
        separatorBuilder:
            (_, __) => const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Icon(Icons.chevron_right, size: 18),
            ),
        itemBuilder: (context, index) {
          final crumb = breadcrumbs[index];
          final isLast = index == breadcrumbs.length - 1;
          return GestureDetector(
            onTap: isLast ? null : () => onTapped?.call(index),
            child: Center(
              child: Text(
                crumb.title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color:
                      isLast
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.primary,
                  fontWeight: isLast ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
