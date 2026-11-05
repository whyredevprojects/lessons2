import 'package:material_ui/material_ui.dart';

/// The app-wide look. Stored by name in `AppSettings.appearance`; each app
/// maps it to its own themes. [paper] is a light theme with a warm page.
enum AppearanceMode {
  /// Follow the device: light by day, dark by night (never paper).
  system,
  light,
  dark,
  paper;

  /// The mode saved as [name]; unknown or missing names are [system].
  static AppearanceMode fromName(String? name) =>
      values.asNameMap()[name] ?? system;

  /// The `MaterialApp.themeMode` for this look (paper is a light theme).
  ThemeMode get themeMode => switch (this) {
    system => ThemeMode.system,
    light || paper => ThemeMode.light,
    dark => ThemeMode.dark,
  };
}
