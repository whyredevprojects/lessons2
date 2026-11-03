import 'package:flutter/material.dart';

/// Search in the text. (Skeleton: not built yet.)
class SearchPage extends StatelessWidget {
  const SearchPage({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  Widget build(BuildContext context) =>
      const Material(child: Center(child: Text('Search is not built yet')));
}
