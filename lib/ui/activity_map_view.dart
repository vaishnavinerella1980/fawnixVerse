import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'activity_map_view_impl.dart'
    if (dart.library.html) 'activity_map_view_web.dart';

class ActivityMapView extends StatelessWidget {
  final LatLng? start;
  final LatLng? end;
  final double height;

  const ActivityMapView({
    super.key,
    required this.start,
    required this.end,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return buildActivityMapView(
      context: context,
      start: start,
      end: end,
      height: height,
    );
  }
}
