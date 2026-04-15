import 'package:hive_ce/hive_ce.dart';
import '../src/models/downloaded_lecture.dart';

@GenerateAdapters([AdapterSpec<DownloadedLecture>()])
part 'hive_adapters.g.dart';
