/// Several books in the text shell's reader (`text_shell`'s `bookRoute`): a
/// home that lists them, and each one's contents down to its chapters, as
/// deep as the book goes.
///
/// An app describes its books with a [TextLibrary], mounts [libraryRoute]
/// where it would mount `bookRoute`, and adds [textLibraryOverrides] after
/// `textReaderOverrides`. The words come from its own `TextSource`, by
/// chapter key.
library;

export 'src/contents_path.dart';
export 'src/library.dart';
export 'src/library_providers.dart' show textLibraryOverrides;
export 'src/library_route.dart';
