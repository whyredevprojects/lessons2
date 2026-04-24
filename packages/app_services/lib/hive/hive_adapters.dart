import 'package:hive_ce/hive_ce.dart';
import 'package:data_models/data_models.dart';

@GenerateAdapters([
  AdapterSpec<FavoriteItem>(),
  AdapterSpec<RecentItem>(),
  AdapterSpec<PlaybackPositionItem>(),
  AdapterSpec<BreadcrumbRef>(),
  AdapterSpec<BreadcrumbRefType>(),
], firstTypeId: 0)
part 'hive_adapters.g.dart';
