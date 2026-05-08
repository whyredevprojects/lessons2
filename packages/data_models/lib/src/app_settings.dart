import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';

@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default('home') String startDestination,
    @Default(true) bool autoplayNext,
  }) = _AppSettings;
}

extension AppSettingsX on AppSettings {
  static const _valid = {'home', 'progress', 'favorites'};
  String get effectiveStartDestination =>
      _valid.contains(startDestination) ? startDestination : 'home';
}
