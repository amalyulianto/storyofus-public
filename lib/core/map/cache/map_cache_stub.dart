import 'package:flutter_map/flutter_map.dart';

Future<void> initMapCache() async {
  // No-op on web
}

TileProvider? getMapCacheTileProvider() {
  // Returns null to fallback to NetworkTileProvider
  return null;
}
