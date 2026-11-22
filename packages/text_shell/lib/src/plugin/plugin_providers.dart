import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../sections/sectioned_text_layout.dart';
import 'text_extension.dart';

part 'plugin_providers.g.dart';

/// The app's [TextLayout], set by `textShellOverrides`.
@Riverpod(keepAlive: true)
TextLayout textLayout(Ref ref) => const SectionedTextLayout();
