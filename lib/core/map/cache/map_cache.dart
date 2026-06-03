import 'package:flutter_map/flutter_map.dart';

Future<void> initMapCache() async {
  // No-op
}

TileProvider getMapCacheTileProvider() {
  // Fall back to standard NetworkTileProvider directly
  return NetworkTileProvider();
}
