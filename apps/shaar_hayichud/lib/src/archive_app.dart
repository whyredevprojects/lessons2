import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:hive_ce/hive_ce.dart';
import 'package:http/http.dart' as http;
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Where the Chassidus Archive app can be had: a page for each platform it
/// is live on, null where it isn't.
///
/// The site publishes them (`site/hugo/static/data/archive-app.json` in the
/// shaar-hayichud-sections repository), so the day the app is in another
/// store, or leaves one, needs no release of this app.
@immutable
class ArchiveAppLinks {
  const ArchiveAppLinks({this.ios, this.android, this.web});

  /// What was live when this was written, until the site's file is read:
  /// Google Play and the web, not yet the App Store.
  static final bundled = ArchiveAppLinks(
    android: Uri.https('play.google.com', '/store/apps/details', {
      'id': 'com.torahlearningtools.archive',
    }),
    web: Uri.https('app.shiurim.torahlearningtools.com', '/'),
  );

  final Uri? ios;
  final Uri? android;
  final Uri? web;

  /// The site's file: an address or null under `ios`, `android` and `web`.
  /// Null when it isn't one; a platform whose address isn't https is off.
  static ArchiveAppLinks? tryParse(String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      Uri? link(String platform) {
        final address = json[platform];
        final uri = address is String ? Uri.tryParse(address) : null;
        return uri != null && uri.isScheme('https') && uri.host.isNotEmpty
            ? uri
            : null;
      }

      return ArchiveAppLinks(
        ios: link('ios'),
        android: link('android'),
        web: link('web'),
      );
    } on Object {
      return null;
    }
  }

  /// The page for the device this runs on; null for none, and no banner.
  Uri? get here => kIsWeb
      ? web
      : switch (defaultTargetPlatform) {
          TargetPlatform.iOS => ios,
          TargetPlatform.android => android,
          _ => null,
        };
}

/// Reads [ArchiveAppLinks] as the catalog is read: what was fetched last time
/// (else [ArchiveAppLinks.bundled]), then the site's in the background for the
/// next launch, so the page never moves under the reader.
class ArchiveAppLinksLoader {
  ArchiveAppLinksLoader(this._box, {this._client});

  static final url = Uri.parse(
    'https://www.shaarhayichudresources.com/data/archive-app.json',
  );
  static const _key = 'archive-app.json';

  final Box<String> _box;
  final http.Client? _client;

  static Future<ArchiveAppLinksLoader> open() async =>
      ArchiveAppLinksLoader(await Hive.openBox<String>('archive_app'));

  ArchiveAppLinks load() {
    final cached = _box.get(_key);
    return (cached == null ? null : ArchiveAppLinks.tryParse(cached)) ??
        ArchiveAppLinks.bundled;
  }

  /// Never throws: offline, a 404 or anything unreadable leaves what there is.
  Future<void> refresh() async {
    final client = _client ?? http.Client();
    try {
      final response = await client
          .get(url)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) return;
      final body = utf8.decode(response.bodyBytes);
      if (ArchiveAppLinks.tryParse(body) == null) return;
      await _box.put(_key, body);
    } on Object {
      // Next time.
    } finally {
      if (_client == null) client.close();
    }
  }
}

/// Tells the readers of this app about the Chassidus Archive app, which has
/// all that this one has; over the book's contents. Opens [page].
class ArchiveAppBanner extends StatelessWidget {
  const ArchiveAppBanner({super.key, required this.page});

  final Uri page;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final words = context.l10n;
    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          try {
            await launchUrl(page, mode: LaunchMode.externalApplication);
          } on PlatformException {
            // Nothing to open it with.
          }
        },
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      words.pick(
                        en: 'Check out the new Chassidus Archive app',
                        he: 'אפליקציה חדשה: Chassidus Archive',
                      ),
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      words.pick(
                        en:
                            'It has Shaar HaYichud with these classes, and '
                            'much more: Tanya, Likkutei Torah and thousands '
                            'of other classes.',
                        he:
                            'יש בה שער היחוד עם השיעורים שכאן, ועוד הרבה: '
                            'תניא, לקוטי תורה ואלפי שיעורים נוספים.',
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.open_in_new, size: 20, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
