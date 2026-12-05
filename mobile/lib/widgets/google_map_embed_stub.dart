import 'package:flutter/widgets.dart';

/// Non-web stub for Google Maps & Street View embeds.
/// Returns null so vector map fallbacks render cleanly in tests and desktop VMs.
Widget? buildGoogleMapEmbed({
  required double lat,
  required double lng,
  required int zoom,
  String mapType = 'm',
}) =>
    null;

Widget? buildLiveRouteMapEmbed({
  required double driverLat,
  required double driverLng,
  required double pickupLat,
  required double pickupLng,
  bool streetView = false,
}) =>
    null;

Future<({double lat, double lng})?> getBrowserGpsPosition() async => null;

void openInGoogleMaps(double lat, double lng) {}

void openGoogleStreetView(double lat, double lng) {}

void openGoogleDirections({
  required double fromLat,
  required double fromLng,
  required double toLat,
  required double toLng,
}) {}
