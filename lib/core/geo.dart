// Geolocation + reverse geocoding.

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';

/// Fallback map centre when location is unavailable: roughly Azerbaijan.
const double kDefaultLat = 40.1431;
const double kDefaultLng = 47.5769;

class CurrentLocation {
  const CurrentLocation(this.lat, this.lng, {required this.fromDevice});
  final double lat;
  final double lng;

  /// True when the coordinates came from the device (not the fallback).
  final bool fromDevice;
}

/// Best-effort current position. The WHOLE attempt (permission prompt,
/// last-known read, fresh fix) is bounded by one timeout so this always
/// resolves, falling back to [kDefaultLat]/[kDefaultLng].
Future<CurrentLocation> getCurrentLocation({
  double fallbackLat = kDefaultLat,
  double fallbackLng = kDefaultLng,
  Duration timeout = const Duration(seconds: 8),
}) {
  final fallback = CurrentLocation(fallbackLat, fallbackLng, fromDevice: false);
  Future<CurrentLocation> attempt() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return fallback;
      final pos = await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
          );
      return CurrentLocation(pos.latitude, pos.longitude, fromDevice: true);
    } catch (_) {
      return fallback;
    }
  }

  return attempt().timeout(timeout, onTimeout: () => fallback);
}

/// Whether location is already allowed — never prompts.
Future<bool> hasLocationPermission() async {
  try {
    final p = await Geolocator.checkPermission();
    return p == LocationPermission.always || p == LocationPermission.whileInUse;
  } catch (_) {
    return false;
  }
}

final Dio _nominatim = Dio(BaseOptions(
  baseUrl: 'https://nominatim.openstreetmap.org',
  headers: {'User-Agent': 'Fermachi/1.0 (mobile)'},
  connectTimeout: const Duration(seconds: 10),
  receiveTimeout: const Duration(seconds: 10),
));

/// A coarse region/locality name for a point, or null. Never throws.
Future<String?> reverseGeocodeRegion(double lat, double lng, [String lang = 'az']) async {
  try {
    final r = await _nominatim.get<dynamic>('/reverse',
        queryParameters: {'format': 'jsonv2', 'lat': lat, 'lon': lng, 'accept-language': lang});
    final a = (r.data is Map ? r.data['address'] : null) as Map? ?? const {};
    for (final k in const ['state', 'region', 'county', 'city', 'town', 'village', 'municipality']) {
      final v = a[k];
      if (v is String && v.isNotEmpty) return v;
    }
    return null;
  } catch (_) {
    return null;
  }
}

/// A short place name for a point ("Hirkan, Lənkəran rayonu"): the
/// settlement, then the district. Null when nothing is known. Never throws.
Future<String?> reverseGeocodePlace(double lat, double lng, [String lang = 'az']) async {
  try {
    final r = await _nominatim.get<dynamic>('/reverse',
        queryParameters: {'format': 'jsonv2', 'lat': lat, 'lon': lng, 'accept-language': lang, 'zoom': 14});
    final a = (r.data is Map ? r.data['address'] : null) as Map? ?? const {};
    String? first(List<String> keys) {
      for (final k in keys) {
        final v = a[k];
        if (v is String && v.isNotEmpty) return v;
      }
      return null;
    }

    final parts = <String>{?first(const ['village', 'town', 'city', 'hamlet', 'suburb']), ?first(const ['county', 'state', 'region'])};
    return parts.isEmpty ? null : parts.join(', ');
  } catch (_) {
    return null;
  }
}
