import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A row of Settings, or null while there is nothing to set. Built with the
/// page: watch what it shows with [ref].
typedef SettingsRow = Widget? Function(BuildContext context, WidgetRef ref);

/// What Settings offers about reading a text; the section shows only when a
/// row does. Set by a shell with a text, from what its app adds to the
/// reader; none by default.
final readingSettingsProvider = Provider<List<SettingsRow>>(
  (ref) => const [],
  name: 'readingSettings',
);
