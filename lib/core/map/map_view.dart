import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:latlong2/latlong.dart';
import 'package:pointofu_flutter/core/theme/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:pointofu_flutter/core/map/cache/map_cache.dart';
import 'package:pointofu_flutter/core/widgets/widgets.dart';

class MapView extends StatefulWidget {
  final LatLng initialCenter;
  final double initialZoom;
  final MapController? mapController;
  final List<Marker> markers;
  final bool useClusters;
  final Function(List<Marker>)? onClusterTap;
  final Function(Marker)? onMarkerTap;
  final bool disableInteraction;
  final ValueChanged<MapEventMoveEnd>? onMapMoveEnd;
  final Widget? tileLayer;
  final List<Widget>? extraLayers;
  final EdgeInsets? fitPadding;
  final void Function(TapPosition, LatLng)? onTap;

  const MapView({
    super.key,
    required this.initialCenter,
    required this.initialZoom,
    this.mapController,
    this.markers = const [],
    this.useClusters = false,
    this.onClusterTap,
    this.onMarkerTap,
    this.disableInteraction = false,
    this.onMapMoveEnd,
    this.tileLayer,
    this.extraLayers,
    this.fitPadding,
    this.onTap,
  });

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapClusterData {
  final int totalCount;
  final Color? dominantColor;
  final String? dominantEmoji;

  _MapClusterData({
    required this.totalCount,
    this.dominantColor,
    this.dominantEmoji,
  });
}

class _MapViewState extends State<MapView> {
  late MapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = widget.mapController ?? MapController();
  }

  _MapClusterData _extractClusterData(List<Marker> markers) {
    int totalCount = 0;
    final Map<Color, int> colorCounts = {};
    final Map<String, int> emojiCounts = {};

    for (final m in markers) {
      int markerStoryCount = 1;
      Color? markerColor;
      String? markerEmoji;

      // Extract the widget recursively to find MapClusterWidget
      Widget? currentWidget = m.child;
      while (currentWidget != null) {
        if (currentWidget is MapClusterWidget) {
          markerStoryCount = currentWidget.count;
          markerColor = currentWidget.color;
          markerEmoji = currentWidget.emoji;
          break;
        } else if (currentWidget is GestureDetector) {
          currentWidget = currentWidget.child;
        } else if (currentWidget is InkWell) {
          currentWidget = currentWidget.child;
        } else {
          break;
        }
      }

      totalCount += markerStoryCount;
      if (markerColor != null) {
        colorCounts[markerColor] = (colorCounts[markerColor] ?? 0) + markerStoryCount;
      }
      if (markerEmoji != null) {
        emojiCounts[markerEmoji] = (emojiCounts[markerEmoji] ?? 0) + markerStoryCount;
      }
    }

    Color? dominantColor;
    int maxColorCount = 0;
    colorCounts.forEach((color, count) {
      if (count > maxColorCount) {
        maxColorCount = count;
        dominantColor = color;
      }
    });

    String? dominantEmoji;
    int maxEmojiCount = 0;
    emojiCounts.forEach((emoji, count) {
      if (count > maxEmojiCount) {
        maxEmojiCount = count;
        dominantEmoji = emoji;
      }
    });

    return _MapClusterData(
      totalCount: totalCount,
      dominantColor: dominantColor,
      dominantEmoji: dominantEmoji,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mapUrl = isDark
        ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
        : 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png';

    return LayoutBuilder(
      builder: (context, constraints) {
        final calculatedMinZoom = max(
          0.0,
          log(constraints.maxHeight / 256) / ln2,
        );

        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: widget.initialCenter,
                initialZoom: widget.initialZoom,
                minZoom: calculatedMinZoom,
                cameraConstraint: CameraConstraint.contain(
                  bounds: LatLngBounds(
                    const LatLng(-85.051128, -180),
                    const LatLng(85.051128, 180),
                  ),
                ),
                interactionOptions: widget.disableInteraction
                    ? const InteractionOptions(flags: InteractiveFlag.none)
                    : InteractionOptions(
                        // On web, disable flutter_map's built-in scroll zoom
                        // so our DOM-level handler in trackpad_zoom_handler_web.dart
                        // has exclusive control and the browser doesn't double-zoom.
                        // Pinch zoom is kept enabled for mobile touch devices.
                        flags: kIsWeb
                            ? InteractiveFlag.all & ~InteractiveFlag.scrollWheelZoom
                            : InteractiveFlag.all,
                        rotationThreshold: 60.0,
                      ),
                onMapEvent: (event) {
                  if (event is MapEventMoveEnd && widget.onMapMoveEnd != null) {
                    widget.onMapMoveEnd!(event);
                  }
                },
                onTap: widget.onTap,
              ),
              children: [
                widget.tileLayer ??
                    TileLayer(
                      urlTemplate: mapUrl,
                      subdomains: const ['a', 'b', 'c', 'd'],
                      retinaMode: true,
                      tileProvider: getMapCacheTileProvider(),
                    ),
                CurrentLocationLayer(
                  style: const LocationMarkerStyle(
                    marker: GlowingLocationMarker(),
                    markerSize: Size(60, 60),
                    markerDirection: MarkerDirection.heading,
                  ),
                ),
                if (widget.useClusters)
                  MarkerClusterLayerWidget(
                    options: MarkerClusterLayerOptions(
                      onClusterTap: (cluster) {
                        if (widget.onClusterTap != null) {
                          widget.onClusterTap!(cluster.markers.toList());
                        } else {
                          _mapController.fitCamera(
                            CameraFit.bounds(
                              bounds: cluster.bounds,
                              padding:
                                  widget.fitPadding ?? const EdgeInsets.all(50),
                            ),
                          );
                        }
                      },
                      maxClusterRadius: 45,
                      size: const Size(48, 48),
                      markers: widget.markers,
                      builder: (context, markers) {
                        final data = _extractClusterData(markers.toList());
                        return Center(
                          child: MapClusterWidget(
                            count: data.totalCount,
                            color: data.dominantColor,
                            emoji: data.dominantEmoji,
                          ),
                        );
                      },
                    ),
                  )
                else
                  MarkerLayer(markers: widget.markers),
                ...?widget.extraLayers,
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: kIsWeb
                  ? 0.0
                  : 64.0 + MediaQuery.paddingOf(context).bottom + 8.0,
              child: const RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('© OpenStreetMap contributors © CARTO'),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    if (widget.mapController == null) {
      _mapController.dispose();
    }
    super.dispose();
  }
}

class GlowingLocationMarker extends StatefulWidget {
  const GlowingLocationMarker({super.key});

  @override
  State<GlowingLocationMarker> createState() => _GlowingLocationMarkerState();
}

class _GlowingLocationMarkerState extends State<GlowingLocationMarker>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: false);

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer glowing ring
            Container(
              width: 20 + (40 * _animation.value),
              height: 20 + (40 * _animation.value),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withAlpha(
                  ((1.0 - _animation.value) * 255).toInt(),
                ),
              ),
            ),
            // Inner solid dot
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
                border: Border.all(color: Colors.white, width: 3),
              ),
            ),
          ],
        );
      },
    );
  }
}
