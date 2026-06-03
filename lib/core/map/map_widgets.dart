import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

Marker buildUserLocationMarker(LatLng position) {
  return Marker(
    point: position,
    width: 22,
    height: 22,
    child: Container(
      decoration: BoxDecoration(
        color: Colors.blueAccent,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withAlpha(102),
            blurRadius: 8,
            spreadRadius: 3,
          ),
        ],
      ),
    ),
  );
}
