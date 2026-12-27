import 'package:freezed_annotation/freezed_annotation.dart';

import 'media_representation.dart';

part 'app_settings.freezed.dart';

/// Limits of the automatic-download settings.
const kAutoDownloadLookAheadMax = 5;
const kAutoDownloadMaxKeptMin = 2;
const kAutoDownloadMaxKeptMax = 20;

@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default('home') String startDestination,
    @Default(true) bool autoplayNext,

    /// Download a class after a short listen, and the classes after it.
    @Default(false) bool autoDownload,

    /// How many classes after the current one to download automatically
    /// (0–5). Capped silently to one less than [autoDownloadMaxKept].
    @Default(2) int autoDownloadLookAhead,

    /// How many automatic downloads to keep (2–20); the oldest go first.
    @Default(10) int autoDownloadMaxKept,

    /// Wait for Wi-Fi before downloading automatically.
    @Default(true) bool autoDownloadWifiOnly,

    /// The app's look, by name: 'system' (follow the device), 'light',
    /// 'dark' or 'paper'. Each app maps the name to its themes; unknown
    /// names read as 'system'.
    @Default('system') String appearance,

    /// The interface's language, by code ('en', 'he'), or 'system' to follow
    /// the device; unknown codes read as 'system'.
    @Default('system') String language,

    /// The one language of classes that Emunas browsed before it had the
    /// language filter, which takes it over; nothing else reads it.
    String? areaId,

    /// The [MediaRepresentation.version] preferred for every class that has
    /// it; null for the original.
    String? audioVersion,
  }) = _AppSettings;
}
