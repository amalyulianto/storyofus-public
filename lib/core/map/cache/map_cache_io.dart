import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';

Future<void> initMapCache() async {
  try {
    await FMTCObjectBoxBackend().initialise();
    await const FMTCStore('mapStore').manage.create();
  } catch (e) {
    debugPrint("FMTC init error: $e");
  }
}

TileProvider? getMapCacheTileProvider() {
  return const FMTCStore('mapStore').getTileProvider();
}
