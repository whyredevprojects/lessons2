import 'package:app_data/app_data.dart';
import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:flutter/foundation.dart' show compute;

/// What the app opens with; the notes and the sefarim's words are read as they
/// are opened.
typedef ArchiveContents = ({ArchiveCatalog catalog, List<ArchiveBook> books});

/// Where the data is, for an app at [page] (a browser's address). As the
/// account's servers: previews of the web build, and one run on a developer's
/// computer, read what the archive's staging branch made.
DataSource<ArchiveContents> archiveData({Uri? page}) {
  final host = (page ?? Uri.base).host;
  final staging = host == 'localhost' || host.endsWith('.lessons2.pages.dev');
  return DataSource(
    server: staging ? stagingDataServer : archiveDataServer,
    manifest: manifestAddress,
    parse: archiveBuild,
    first: const {catalogFile, contentsFile},
    read: (load) async => (
      catalog: await compute(parseCatalog, await load(catalogFile)),
      books: parseLibrary(await load(contentsFile)),
    ),
  );
}

final stagingDataServer = Uri.https(
  'app-data-staging.shiurim.torahlearningtools.com',
);

DataBuild archiveBuild(String manifest) {
  final build = parseManifest(manifest);
  return DataBuild(
    id: build.build,
    files: {
      for (final f in build.files.values)
        f.path: DataFile(
          address: fileAddress(f),
          bytes: f.bytes,
          sha256: f.sha256,
        ),
    },
  );
}
