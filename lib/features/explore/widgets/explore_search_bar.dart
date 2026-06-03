import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:pointofu_flutter/core/widgets/widgets.dart';

class ExploreSearchBar extends StatelessWidget {
  final bool isWeb;
  final Function(LatLng coords, String name) onLocationSelected;

  const ExploreSearchBar({
    super.key,
    required this.isWeb,
    required this.onLocationSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (isWeb) {
      return LocationSearchBar(
        width: 450,
        onLocationSelected: onLocationSelected,
        hintText: "Search a location",
      );
    } else {
      return Row(
        children: [
          Expanded(
            child: LocationSearchBar(
              onLocationSelected: onLocationSelected,
              hintText: "Search location",
            ),
          ),
        ],
      );
    }
  }
}
