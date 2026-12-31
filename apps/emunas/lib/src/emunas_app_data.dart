import 'package:app_data/app_data.dart';
import 'package:emunas_data/emunas_data.dart';

/// What the app opens with; the notes are read as they are opened.
typedef EmunasContents = ({EmunasCatalog catalog, TanyaTimings timings});

const _catalog = 'catalog.json';
const _timings = 'tanya-timings.json';

/// The data that the emunas repository builds and serves
/// (its `packages/app-data/README.md`).
final emunasData = DataSource<EmunasContents>(
  server: Uri.https('app-data.emunas.com'),
  manifest: 'v1/manifest.json',
  parse: (text) => parseDataManifest(text, schema: '1', folder: 'v1'),
  first: const {_catalog, _timings},
  read: (load) async => (
    catalog: parseCatalog(await load(_catalog)),
    timings: parseTanyaTimings(await load(_timings)),
  ),
);

/// The notes of the class [classId], if it has any.
Future<ClassNotes> loadNotes(LoadFile load, String classId) async =>
    parseClassNotes(await load('notes/$classId.json'));
