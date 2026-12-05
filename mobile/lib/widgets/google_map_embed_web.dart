import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui_web' as ui_web;
import 'package:flutter/widgets.dart';

@JS('window')
external JSObject get _window;

@JS('document')
external JSObject get _document;

final Set<String> _registeredViewTypes = <String>{};

/// Renders a live, interactive Google Maps iframe on Flutter Web without requiring a billing API key.
/// Supports dynamic lat/lng centering, radius-based zoom, and Map (`m`) / Satellite (`k`) layers.
Widget? buildGoogleMapEmbed({
  required double lat,
  required double lng,
  required int zoom,
  String mapType = 'm',
}) {
  final latStr = lat.toStringAsFixed(5);
  final lngStr = lng.toStringAsFixed(5);
  final viewType = 'cij-gmaps-$latStr-$lngStr-z$zoom-$mapType';

  if (!_registeredViewTypes.contains(viewType)) {
    _registeredViewTypes.add(viewType);
    final embedUrl =
        'https://maps.google.com/maps?q=$latStr,$lngStr&z=$zoom&t=$mapType&output=embed&hl=id';

    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      final iframe = _document.callMethod<JSObject>('createElement'.toJS, 'iframe'.toJS);
      iframe.setProperty('src'.toJS, embedUrl.toJS);
      iframe.setProperty('loading'.toJS, 'lazy'.toJS);
      iframe.setProperty('referrerPolicy'.toJS, 'no-referrer-when-downgrade'.toJS);
      iframe.setProperty('allowFullScreen'.toJS, true.toJS);

      final style = iframe.getProperty<JSObject>('style'.toJS);
      style.setProperty('border'.toJS, '0'.toJS);
      style.setProperty('width'.toJS, '100%'.toJS);
      style.setProperty('height'.toJS, '100%'.toJS);
      style.setProperty('display'.toJS, 'block'.toJS);

      return iframe;
    });
  }

  return HtmlElementView(
    key: ValueKey(viewType),
    viewType: viewType,
  );
}

/// Renders either an interactive Google Maps route (`saddr -> daddr`) or
/// Google Street View (`output=svembed`) iframe on Flutter Web.
Widget? buildLiveRouteMapEmbed({
  required double driverLat,
  required double driverLng,
  required double pickupLat,
  required double pickupLng,
  bool streetView = false,
}) {
  final dLat = driverLat.toStringAsFixed(4);
  final dLng = driverLng.toStringAsFixed(4);
  final pLat = pickupLat.toStringAsFixed(4);
  final pLng = pickupLng.toStringAsFixed(4);
  final mode = streetView ? 'sv' : 'route';
  final viewType = 'cij-live-$mode-$dLat-$dLng-$pLat-$pLng';

  if (!_registeredViewTypes.contains(viewType)) {
    _registeredViewTypes.add(viewType);
    final sameSpot =
        (driverLat - pickupLat).abs() < 0.0004 &&
        (driverLng - pickupLng).abs() < 0.0004;
    final String embedUrl;
    if (streetView) {
      embedUrl =
          'https://maps.google.com/maps?layer=c&cbll=$dLat,$dLng&cbp=12,0,,0,0&output=svembed&hl=id';
    } else if (sameSpot) {
      embedUrl =
          'https://maps.google.com/maps?q=$pLat,$pLng&z=17&t=m&output=embed&hl=id';
    } else {
      embedUrl =
          'https://maps.google.com/maps?saddr=$dLat,$dLng&daddr=$pLat,$pLng&output=embed&hl=id';
    }

    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      final iframe =
          _document.callMethod<JSObject>('createElement'.toJS, 'iframe'.toJS);
      iframe.setProperty('src'.toJS, embedUrl.toJS);
      iframe.setProperty('loading'.toJS, 'lazy'.toJS);
      iframe.setProperty(
        'referrerPolicy'.toJS,
        'no-referrer-when-downgrade'.toJS,
      );
      iframe.setProperty('allowFullScreen'.toJS, true.toJS);

      final style = iframe.getProperty<JSObject>('style'.toJS);
      style.setProperty('border'.toJS, '0'.toJS);
      style.setProperty('width'.toJS, '100%'.toJS);
      style.setProperty('height'.toJS, '100%'.toJS);
      style.setProperty('display'.toJS, 'block'.toJS);

      return iframe;
    });
  }

  return HtmlElementView(
    key: ValueKey(viewType),
    viewType: viewType,
  );
}

/// Requests the user's real live GPS coordinates from browser navigator.geolocation.
Future<({double lat, double lng})?> getBrowserGpsPosition() async {
  try {
    final navigator = _window.getProperty<JSObject?>('navigator'.toJS);
    final geolocation = navigator?.getProperty<JSObject?>('geolocation'.toJS);
    if (geolocation == null) return null;

    final completer = Completer<({double lat, double lng})?>();

    void onSuccess(JSObject pos) {
      try {
        final coords = pos.getProperty<JSObject>('coords'.toJS);
        final lat = coords.getProperty<JSNumber>('latitude'.toJS).toDartDouble;
        final lng = coords.getProperty<JSNumber>('longitude'.toJS).toDartDouble;
        if (!completer.isCompleted) {
          completer.complete((lat: lat, lng: lng));
        }
      } catch (_) {
        if (!completer.isCompleted) completer.complete(null);
      }
    }

    void onError(JSObject _) {
      if (!completer.isCompleted) completer.complete(null);
    }

    final options = JSObject()
      ..setProperty('enableHighAccuracy'.toJS, true.toJS)
      ..setProperty('timeout'.toJS, 8000.toJS);

    geolocation.callMethod<JSAny?>(
      'getCurrentPosition'.toJS,
      onSuccess.toJS,
      onError.toJS,
      options,
    );

    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () => null,
    );
  } catch (_) {
    return null;
  }
}

/// Opens the coordinates in full Google Maps in a new browser tab.
void openInGoogleMaps(double lat, double lng) {
  try {
    final url = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    _window.callMethod<JSAny?>('open'.toJS, url.toJS, '_blank'.toJS);
  } catch (_) {}
}

/// Opens Google Street View panorama at the driver's live location.
void openGoogleStreetView(double lat, double lng) {
  try {
    final url =
        'https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=$lat,$lng';
    _window.callMethod<JSAny?>('open'.toJS, url.toJS, '_blank'.toJS);
  } catch (_) {}
}

/// Opens turn-by-turn Google Maps directions from driver to pickup point.
void openGoogleDirections({
  required double fromLat,
  required double fromLng,
  required double toLat,
  required double toLng,
}) {
  try {
    final url =
        'https://www.google.com/maps/dir/?api=1&origin=$fromLat,$fromLng&destination=$toLat,$toLng&travelmode=driving';
    _window.callMethod<JSAny?>('open'.toJS, url.toJS, '_blank'.toJS);
  } catch (_) {}
}
