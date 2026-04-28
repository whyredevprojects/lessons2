import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart';

// --- BreadcrumbRef serialization ---

Map<String, dynamic> breadcrumbToJson(BreadcrumbRef b) => {
  'type': b.type.name,
  'id': b.id,
};

BreadcrumbRef breadcrumbFromJson(Map<String, dynamic> json) => BreadcrumbRef(
  type: BreadcrumbRefType.values.byName(json['type'] as String),
  id: json['id'] as String,
);

List<BreadcrumbRef> breadcrumbsFromJson(dynamic json) {
  if (json == null) return [];
  if (json is! List) return [];
  return json
      .whereType<Map<String, dynamic>>()
      .map(breadcrumbFromJson)
      .toList();
}

// --- Row → model conversions ---

FavoriteItem favoriteFromRow(Map<String, dynamic> row) => FavoriteItem(
  targetKey: row['target_key'] as String,
  title: row['title'] as String,
  savedAt: DateTime.parse(row['saved_at'] as String),
  breadcrumbs: breadcrumbsFromJson(row['breadcrumbs']),
);

RecentItem recentFromRow(Map<String, dynamic> row) => RecentItem(
  targetKey: row['target_key'] as String,
  title: row['title'] as String,
  playedAt: DateTime.parse(row['played_at'] as String),
  breadcrumbs: breadcrumbsFromJson(row['breadcrumbs']),
);

PlaybackPositionItem playbackPositionFromRow(Map<String, dynamic> row) =>
    PlaybackPositionItem(
      lectureId: row['lecture_id'] as String,
      position: Duration(milliseconds: (row['position_ms'] as num).toInt()),
      duration: row['duration_ms'] != null
          ? Duration(milliseconds: (row['duration_ms'] as num).toInt())
          : null,
      updatedAt: DateTime.parse(row['updated_at'] as String),
    );

void logSupabaseError(String context, Object error) {
  debugPrint('[$context] Supabase error (silent): $error');
}
