import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'plain_text_layout.dart';
import 'text_extension.dart';

part 'plugin_providers.g.dart';

/// The app's [TextLayout], set by `textShellOverrides`.
@Riverpod(keepAlive: true)
TextLayout textLayout(Ref ref) => const PlainTextLayout();

/// The app's [ReaderPlugin]s, in its order, set by `textShellOverrides`.
@Riverpod(keepAlive: true)
List<ReaderPlugin> readerPlugins(Ref ref) => const [];
