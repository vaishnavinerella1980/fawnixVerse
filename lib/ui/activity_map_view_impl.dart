import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

Widget buildActivityMapView({
  required BuildContext context,
  required LatLng? start,
  required LatLng? end,
  required double height,
}) {
  final hasCoords = start != null || end != null;
  if (!hasCoords) {
    return _emptyMap(height);
  }

  final markers = <Marker>{};
  if (start != null) {
    markers.add(
      Marker(
        markerId: const MarkerId("start"),
        position: start,
        infoWindow: const InfoWindow(title: "Start"),
      ),
    );
  }
  if (end != null) {
    markers.add(
      Marker(
        markerId: const MarkerId("end"),
        position: end,
        infoWindow: const InfoWindow(title: "End"),
      ),
    );
  }

  return SizedBox(
    height: height,
    width: double.infinity,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: start ?? end ?? const LatLng(0, 0),
          zoom: 14,
        ),
        markers: markers,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: true,
        onMapCreated: (controller) {
          if (start != null && end != null) {
            final bounds = _boundsFromPoints([start, end]);
            controller.animateCamera(
              CameraUpdate.newLatLngBounds(bounds, 48),
            );
          }
        },
      ),
    ),
  );
}

LatLngBounds _boundsFromPoints(List<LatLng> points) {
  var minLat = points.first.latitude;
  var maxLat = points.first.latitude;
  var minLng = points.first.longitude;
  var maxLng = points.first.longitude;
  for (final p in points.skip(1)) {
    minLat = math.min(minLat, p.latitude);
    maxLat = math.max(maxLat, p.latitude);
    minLng = math.min(minLng, p.longitude);
    maxLng = math.max(maxLng, p.longitude);
  }
  return LatLngBounds(
    southwest: LatLng(minLat, minLng),
    northeast: LatLng(maxLat, maxLng),
  );
}

Widget _emptyMap(double height) {
  return Container(
    height: height,
    width: double.infinity,
    decoration: BoxDecoration(
      color: const Color(0xFFF1F3F7),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE1E5EE)),
    ),
    alignment: Alignment.center,
    child: const Text(
      "No map preview available",
      style: TextStyle(color: Colors.black54),
    ),
  );
}
