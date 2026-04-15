import 'package:hive_ce/hive_ce.dart';
import 'package:data_models/data_models.dart';

@GenerateAdapters([
  AdapterSpec<FavoriteItem>(),
  AdapterSpec<RecentItem>(),
])
part 'hive_adapters.g.dart';
