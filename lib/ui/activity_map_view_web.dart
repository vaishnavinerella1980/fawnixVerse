import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

Widget buildActivityMapView({
  required BuildContext context,
  required LatLng? start,
  required LatLng? end,
  required double height,
}) {
  return _WebActivityMapView(
    start: start,
    end: end,
    height: height,
  );
}

class _WebActivityMapView extends StatefulWidget {
  final LatLng? start;
  final LatLng? end;
  final double height;

  const _WebActivityMapView({
    required this.start,
    required this.end,
    required this.height,
  });

  @override
  State<_WebActivityMapView> createState() => _WebActivityMapViewState();
}

class _WebActivityMapViewState extends State<_WebActivityMapView> {
  late final String _viewType;
  html.IFrameElement? _iframe;

  @override
  void initState() {
    super.initState();
    _viewType = "activity-map-${DateTime.now().microsecondsSinceEpoch}";
    final url = _buildEmbedUrl(widget.start, widget.end);

    _iframe = html.IFrameElement()
      ..src = url
      ..style.border = "0"
      ..style.width = "100%"
      ..style.height = "100%"
      ..style.borderRadius = "12px";

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      return _iframe!;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasCoords = widget.start != null || widget.end != null;
    if (!hasCoords) {
      return _emptyMap(widget.height);
    }

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: HtmlElementView(viewType: _viewType),
      ),
    );
  }

  String _buildEmbedUrl(LatLng? start, LatLng? end) {
    if (start != null && end != null) {
      final midLat = (start.latitude + end.latitude) / 2;
      final midLng = (start.longitude + end.longitude) / 2;
      return "https://maps.google.com/maps?"
          "saddr=${start.latitude},${start.longitude}"
          "&daddr=${end.latitude},${end.longitude}"
          "&ll=$midLat,$midLng"
          "&z=14"
          "&output=embed";
    }
    final point = start ?? end;
    if (point == null) {
      return "about:blank";
    }
    return "https://maps.google.com/maps?q=${point.latitude},${point.longitude}"
        "&z=15&output=embed";
  }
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
