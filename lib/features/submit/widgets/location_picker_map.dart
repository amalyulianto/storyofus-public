import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/core/widgets/widgets.dart';
import 'package:pointofu_flutter/core/map/map_view.dart';
import 'package:pointofu_flutter/features/submit/widgets/glass_card.dart';

class LocationPickerMap extends StatefulWidget {
  final MapController mapController;
  final StoryFeeling selectedFeeling;
  final String selectedLocationName;
  final Function(LatLng center) onMapMoveEnd;
  final Function(LatLng coords, String name) onLocationSelected;
  final VoidCallback onReCenter;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const LocationPickerMap({
    super.key,
    required this.mapController,
    required this.selectedFeeling,
    required this.selectedLocationName,
    required this.onMapMoveEnd,
    required this.onLocationSelected,
    required this.onReCenter,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  @override
  State<LocationPickerMap> createState() => _LocationPickerMapState();
}

class _LocationPickerMapState extends State<LocationPickerMap> {
  final SearchController _searchController = SearchController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        KeyboardListener(
          focusNode: FocusNode(skipTraversal: true),
          onKeyEvent: (event) {
            if (event is KeyDownEvent &&
                (event.logicalKey == LogicalKeyboardKey.enter ||
                    event.logicalKey == LogicalKeyboardKey.numpadEnter)) {
              if (_searchController.text.isNotEmpty) {
                widget.onLocationSelected(
                  const LatLng(0, 0),
                  _searchController.text,
                );
                _searchController.closeView(_searchController.text);
              }
            }
          },
          child: LocationSearchBar(
            onLocationSelected: widget.onLocationSelected,
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Listener(
            onPointerSignal: (event) {
              if (event is PointerScrollEvent) {
                GestureBinding.instance.pointerSignalResolver.register(
                  event,
                  (_) {},
                );
              }
            },
            child: Column(
              children: [
                SizedBox(
                  height: 350,
                  child: Stack(
                    children: [
                      MapView(
                        initialCenter: const LatLng(-7.7956, 110.3695),
                        initialZoom: 13.0,
                        mapController: widget.mapController,
                        onMapMoveEnd: (event) {
                          widget.onMapMoveEnd(event.camera.center);
                        },
                      ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: MarkerIcon(
                            emoji: widget.selectedFeeling.emoji,
                            size: 35,
                            fontSize: 18,
                            isSelected: true,
                            backgroundColor: AppColors.brandPurple,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.black.withAlpha(15),
                                blurRadius: 10,
                              ),
                            ],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildMapControlButton(
                                icon: Icons.add,
                                isTop: true,
                                onPressed: widget.onZoomIn,
                              ),
                              Container(
                                height: 1,
                                width: 32,
                                color: AppColors.black.withAlpha(20),
                              ),
                              _buildMapControlButton(
                                icon: Icons.remove,
                                onPressed: widget.onZoomOut,
                              ),
                              Container(
                                height: 1,
                                width: 32,
                                color: AppColors.black.withAlpha(20),
                              ),
                              _buildMapControlButton(
                                icon: Icons.my_location,
                                isBottom: true,
                                onPressed: widget.onReCenter,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white.withAlpha(100),
                    border: Border(
                      top: BorderSide(color: AppColors.black.withAlpha(20)),
                    ),
                  ),
                  child: widget.selectedLocationName.isEmpty
                      ? const Text(
                          'Move the map to Select Location',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.softGrey,
                          ),
                        )
                      : Text(
                          widget.selectedLocationName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandDeepPurple,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMapControlButton({
    required IconData icon,
    required VoidCallback onPressed,
    bool isTop = false,
    bool isBottom = false,
  }) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isTop ? 8 : 0),
          topRight: Radius.circular(isTop ? 8 : 0),
          bottomLeft: Radius.circular(isBottom ? 8 : 0),
          bottomRight: Radius.circular(isBottom ? 8 : 0),
        ),
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isTop ? 8 : 0),
            topRight: Radius.circular(isTop ? 8 : 0),
            bottomLeft: Radius.circular(isBottom ? 8 : 0),
            bottomRight: Radius.circular(isBottom ? 8 : 0),
          ),
          onTap: onPressed,
          child: Center(
            child: Icon(icon, color: AppColors.brandPurple, size: 16),
          ),
        ),
      ),
    );
  }
}
