import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pointofu_flutter/core/constants/width.dart';
import 'package:pointofu_flutter/core/services/map_service.dart';
import 'package:pointofu_flutter/features/explore/widgets/story_map_popup.dart';
import 'package:pointofu_flutter/features/explore/widgets/map_zoom_controls.dart';
import 'package:pointofu_flutter/features/explore/widgets/user_location_button.dart';
import 'package:pointofu_flutter/features/explore/widgets/explore_map_view.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pointofu_flutter/features/explore/widgets/explore_search_bar.dart';
import 'package:pointofu_flutter/features/stories/providers/story_provider.dart';
import 'package:pointofu_flutter/core/map/trackpad_zoom_handler.dart';
import 'package:pointofu_flutter/features/navigation/screens/main_navigation_screen.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen>
    with AutomaticKeepAliveClientMixin, TickerProviderStateMixin {
  // --- FIELDS ---
  final MapController _mapController = MapController();
  bool _isMouseOverMap = false;

  List<Story>? _selectedStories;

  /// Cleanup function returned by the DOM-level trackpad zoom listener.
  void Function()? _trackpadCleanup;

  // Smooth zoom animation (shared by trackpad pinch AND mouse scroll wheel).
  late AnimationController _zoomAnimController;
  double _zoomAnimStart = 13.0;
  double _zoomAnimTarget = 13.0;

  // --- LIFECYCLE ---
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    // Smooth zoom controller — same curve as the +/− control buttons.
    _zoomAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _zoomAnimController.addListener(() {
      // Interpolate between the start zoom and the target zoom using the
      // controller's current value, shaped by fastOutSlowIn.
      final t = Curves.fastOutSlowIn.transform(_zoomAnimController.value);
      final zoom = _zoomAnimStart + (_zoomAnimTarget - _zoomAnimStart) * t;
      _mapController.move(_mapController.camera.center, zoom);
    });

    // Register a DOM capture-phase listener for trackpad pinch (ctrlKey+wheel)
    // AND mouse scroll wheel. Fires before Flutter's canvas sees the event.
    _trackpadCleanup = setupTrackpadPinchZoom(
      _smoothZoomBy,
      isActive: () => _isMouseOverMap,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndRequestLocationPermission();
    });
  }

  Future<void> _checkAndRequestLocationPermission() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
    } catch (e) {
      // Catch silently on unsupported platforms
    }
  }

  @override
  void dispose() {
    _zoomAnimController.dispose();
    _trackpadCleanup?.call();
    super.dispose();
  }

  // --- EVENT HANDLERS ---

  /// Smoothly zooms the map by [delta] zoom levels, restarting the animation
  /// from the current camera position so rapid events feel fluid rather than jumpy.
  void _smoothZoomBy(double delta) {
    _zoomAnimStart = _mapController.camera.zoom;
    _zoomAnimTarget = (_zoomAnimStart + delta).clamp(2.0, 18.0);
    // forward(from: 0) restarts the animation from the beginning each time,
    // but _zoomAnimStart always reflects where we actually are right now.
    _zoomAnimController.forward(from: 0);
  }

  void _onRefresh() {
    ref.read(storiesProvider.notifier).refresh();
  }

  Future<void> _moveToUserLocation() async {
    final location = await MapService.getCurrentLocationWithPrompt(context);
    if (location != null && mounted) {
      _mapController.move(location, 15.0);
    }
  }

  void _showStoryDetails(List<Story> stories, LatLng location) {
    HapticFeedback.lightImpact();

    // Pan the map to the location when opened so it doesn't get fully
    // covered by the floating bottom popup
    _animatedMapMove(location, 16.0);

    final bool isWeb = MediaQuery.sizeOf(context).width >= 960;
    if (isWeb) {
      if (stories.isNotEmpty) {
        ref.read(activeWebStoriesProvider.notifier).update(stories);
        ref.read(activeWebStoryProvider.notifier).update(stories.first);
        ref
            .read(activeWebOverlayProvider.notifier)
            .update(WebOverlayType.story);
      }
    } else {
      setState(() {
        _selectedStories = stories;
      });
    }
  }

  void _closePopup() {
    final bool isWeb = MediaQuery.sizeOf(context).width >= 960;
    if (isWeb) {
      ref.read(activeWebOverlayProvider.notifier).update(WebOverlayType.none);
      ref.read(activeWebStoryProvider.notifier).update(null);
      ref.read(activeWebStoriesProvider.notifier).update([]);
    } else {
      setState(() {
        _selectedStories = null;
      });
    }
  }

  // --- MAP ANIMATION HELPER ---

  void _animatedMapMove(
    LatLng destLocation,
    double destZoom, {
    double? destRotation,
  }) {
    final latTween = Tween<double>(
      begin: _mapController.camera.center.latitude,
      end: destLocation.latitude,
    );
    final lngTween = Tween<double>(
      begin: _mapController.camera.center.longitude,
      end: destLocation.longitude,
    );
    final zoomTween = Tween<double>(
      begin: _mapController.camera.zoom,
      end: destZoom,
    );
    final rotationTween = destRotation != null
        ? Tween<double>(
            begin: _mapController.camera.rotation,
            end: destRotation,
          )
        : null;

    final controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    final Animation<double> animation = CurvedAnimation(
      parent: controller,
      curve: Curves.fastOutSlowIn,
    );

    controller.addListener(() {
      _mapController.move(
        LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
        zoomTween.evaluate(animation),
      );
      if (rotationTween != null) {
        _mapController.rotate(rotationTween.evaluate(animation));
      }
    });

    animation.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        controller.dispose();
      }
    });

    controller.forward();
  }

  // --- BUILD ---

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final bool isWeb = MediaQuery.sizeOf(context).width >= 960;
    final int activeIndex = ref.watch(webNavigationIndexProvider);
    final bool isExploreActive = activeIndex == 0;

    if (isWeb) {
      // Listen to the webLocationSearchProvider to pan the map
      ref.listen<String?>(webLocationSearchProvider, (prev, query) async {
        if (query != null && query.isNotEmpty) {
          final result = await MapService.searchLocation(query);
          if (result != null) {
            final lat = double.tryParse(result['lat'] ?? '');
            final lon = double.tryParse(result['lon'] ?? '');
            if (lat != null && lon != null) {
              _animatedMapMove(LatLng(lat, lon), 15.0);
            }
          }
        }
      });

      // Listen to activeWebStoryProvider to pan the map to the selected story's coordinate
      ref.listen<Story?>(activeWebStoryProvider, (prev, story) {
        if (story != null) {
          _animatedMapMove(LatLng(story.lat, story.lng), 16.0);
        }
      });
    }

    final zoomControls = MapZoomControls(
      onZoomIn: () {
        final currentZoom = _mapController.camera.zoom;
        _animatedMapMove(_mapController.camera.center, currentZoom + 0.5);
      },
      onZoomOut: () {
        final currentZoom = _mapController.camera.zoom;
        _animatedMapMove(_mapController.camera.center, currentZoom - 0.5);
      },
      onResetBearing: () => _animatedMapMove(
        _mapController.camera.center,
        _mapController.camera.zoom,
        destRotation: 0,
      ),
    );

    final userLocationButton = UserLocationButton(
      isPopupVisible: _selectedStories != null,
      onPressed: _moveToUserLocation,
    );

    final Widget content = Stack(
      children: [
        MouseRegion(
          onEnter: (_) => _isMouseOverMap = true,
          onExit: (_) => _isMouseOverMap = false,
          child: GestureDetector(
            onTap: _closePopup,
            child: ExploreMapView(
              mapController: _mapController,
              selectedStories: _selectedStories,
              onStorySelected: _showStoryDetails,
              onMapTap: _closePopup,
              onRefresh: _onRefresh,
            ),
          ),
        ),
        if (!isWeb || isExploreActive)
          Positioned(
            top: 16 + (isWeb ? 0 : MediaQuery.paddingOf(context).top),
            left: 0,
            right: 0,
            child: Align(
              alignment: Alignment.topCenter,
              child: isWeb
                  ? ExploreSearchBar(
                      isWeb: true,
                      onLocationSelected: (coords, name) =>
                          _animatedMapMove(coords, 15.0),
                    )
                  : SizedBox(
                      width: MediaQuery.of(context).size.width > mobileMaxWidth
                          ? mobileMaxWidth - 32
                          : MediaQuery.of(context).size.width - 32,
                      child: ExploreSearchBar(
                        isWeb: false,
                        onLocationSelected: (coords, name) =>
                            _animatedMapMove(coords, 15.0),
                      ),
                    ),
            ),
          ),
        Positioned(
          top: isWeb ? 80 : 80 + MediaQuery.paddingOf(context).top,
          right: isWeb ? 24 : 16,
          left: isWeb ? null : 0,
          child: isWeb
              ? zoomControls
              : Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: mobileMaxWidth),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: zoomControls,
                    ),
                  ),
                ),
        ),
        Positioned(
          bottom: isWeb ? 24.0 : 0.0,
          right: isWeb ? 24 : 16,
          left: isWeb ? null : 0,
          child: isWeb
              ? userLocationButton
              : Align(
                  alignment: Alignment.bottomCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: mobileMaxWidth),
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom:
                              65 +
                              MediaQuery.paddingOf(context).bottom +
                              16, // Top of bottom navbar
                        ),
                        child: userLocationButton,
                      ),
                    ),
                  ),
                ),
        ),
        if (!isWeb && _selectedStories != null)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: mobileMaxWidth),
                child: StoryMapPopup(
                  stories: _selectedStories!,
                  onClose: _closePopup,
                ),
              ),
            ),
          ),
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      body: isWeb
          ? Padding(
              padding: const EdgeInsets.only(
                top: 8,
                right: 8,
                bottom: 8,
                left: 8,
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: BoxBorder.all(color: AppColors.lightBorder),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withAlpha(12),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: content,
                ),
              ),
            )
          : content,
    );
  }
}
