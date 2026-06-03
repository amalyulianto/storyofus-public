import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'package:pointofu_flutter/core/map/map_view.dart';
import 'package:pointofu_flutter/core/widgets/widgets.dart';
import 'package:pointofu_flutter/features/stories/providers/story_provider.dart';
import 'package:pointofu_flutter/features/navigation/screens/main_navigation_screen.dart';

class ExploreMapView extends ConsumerWidget {
  final MapController mapController;
  final List<Story>? selectedStories;
  final Function(List<Story> stories, LatLng location) onStorySelected;
  final VoidCallback onMapTap;
  final VoidCallback onRefresh;

  const ExploreMapView({
    super.key,
    required this.mapController,
    required this.selectedStories,
    required this.onStorySelected,
    required this.onMapTap,
    required this.onRefresh,
  });

  List<Marker> _buildMarkers(List<Story> stories, Story? activeWebStory) {
    final List<List<Story>> groups = [];
    const distanceCalc = Distance();

    for (final story in stories) {
      bool added = false;
      for (final group in groups) {
        final reference = group.first;
        final dist = distanceCalc.distance(
          LatLng(story.lat, story.lng),
          LatLng(reference.lat, reference.lng),
        );

        if (dist < 30) {
          group.add(story);
          added = true;
          break;
        }
      }
      if (!added) {
        groups.add([story]);
      }
    }

    final List<Marker> markers = [];
    for (final group in groups) {
      final snapPoint = LatLng(group.first.lat, group.first.lng);
      final count = group.length;
      final bool isSelected =
          (selectedStories?.any(
            (selected) => group.any((story) => story.id == selected.id),
          ) ??
          false) ||
          (activeWebStory != null &&
              group.any((story) => story.id == activeWebStory.id));

      final double clusterWidgetSize =
          (count <= 5 ? 26.0 : (count <= 10 ? 30.0 : 34.0)) + 14.0;

      final String? emoji = group.isNotEmpty ? group.first.feeling.emoji : null;
      final Color? feelingColor = group.isNotEmpty
          ? group.first.feeling.backgroundColor
          : null;

      markers.add(
        Marker(
          point: snapPoint,
          width: isSelected ? 54.0 : clusterWidgetSize,
          height: isSelected ? 68.0 : clusterWidgetSize,
          alignment: Alignment.center,
          key: count == 1
              ? ValueKey(group.first)
              : ValueKey('group_${group.first.id}'),
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              onStorySelected(group, snapPoint);
            },
            child: MapClusterWidget(
              count: count,
              isSelected: isSelected,
              emoji: emoji,
              color: feelingColor,
            ),
          ),
        ),
      );
    }

    return markers;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storiesAsyncValue = ref.watch(storiesProvider);
    final activeWebStory = ref.watch(activeWebStoryProvider);

    return storiesAsyncValue.when(
      loading: () => const Center(
        child: LoadingStateWidget(message: 'Exploring the world...'),
      ),
      error: (error, stack) {
        final errStr = error.toString();
        final isOffline =
            errStr.contains('No internet') ||
            errStr.contains('SocketException');

        if (isOffline) {
          return EmptyStateWidget(
            icon: Icons.wifi_off_rounded,
            title: "No Internet Connection",
            subtitle: "Please check your network settings and try again.",
            buttonText: "Try Again",
            onButtonPressed: onRefresh,
          );
        }

        return Center(child: Text("Error: $errStr"));
      },
      data: (stories) {
        final allMarkers = _buildMarkers(stories, activeWebStory);

        // Separate selected markers from clustered markers so that the active selection
        // is never swallowed by clusters when zooming out, keeping it persistently visible.
        final clusteredMarkers = allMarkers
            .where((m) => m.width != 54.0)
            .toList();
        final selectedMarkers = allMarkers
            .where((m) => m.width == 54.0)
            .toList();

        return MapView(
          initialCenter: const LatLng(-7.7956, 110.3695),
          initialZoom: 13.0,
          mapController: mapController,
          markers: clusteredMarkers,
          useClusters: true,
          onTap: (_, __) => onMapTap(),
          onClusterTap: (clusterMarkers) {
            final firstLatLng = clusterMarkers.first.point;
            final isSameLocation = clusterMarkers.every(
              (m) => m.point == firstLatLng,
            );

            if (isSameLocation) {
              final clusterStories = clusterMarkers
                  .map((m) => (m.key as ValueKey<Story>).value)
                  .toList();
              onStorySelected(clusterStories, firstLatLng);
            } else {
              mapController.fitCamera(
                CameraFit.bounds(
                  bounds: LatLngBounds.fromPoints(
                    clusterMarkers.map((m) => m.point).toList(),
                  ),
                  padding: const EdgeInsets.all(50),
                ),
              );
            }
          },
          extraLayers: [
            if (selectedMarkers.isNotEmpty)
              MarkerLayer(markers: selectedMarkers),
          ],
        );
      },
    );
  }
}
