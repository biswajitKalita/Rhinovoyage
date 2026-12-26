import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class LocationResult {
  final String label;
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;
  final bool success;
  final String? error;

  const LocationResult({
    required this.label,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    required this.success,
    this.error,
  });
}

class LocationService {
  static LocationResult? _cached;
  static DateTime? _cachedAt;

  /// Returns an instant cached result if fetched within the last 5 minutes.
  static LocationResult? get cachedLocation {
    if (_cached == null || _cachedAt == null) return null;
    if (DateTime.now().difference(_cachedAt!) > const Duration(minutes: 5)) {
      return null;
    }
    return _cached;
  }

  /// Fast two-phase detection:
  /// 1. Uses cached/last-known position for instant UI feedback via [onQuickResult].
  /// 2. Fetches a fresh high-accuracy fix (`LocationAccuracy.best`) and street-level
  ///    reverse geocoding (`zoom=18`).
  static Future<LocationResult> detectCurrentLocation({
    bool forceFresh = false,
    void Function(LocationResult quick)? onQuickResult,
  }) async {
    try {
      // Phase 1: instant in-memory cache
      if (!forceFresh && cachedLocation != null) {
        onQuickResult?.call(cachedLocation!);
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          label: 'Current location',
          success: false,
          error: 'Location services are turned off.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationResult(
          label: 'Current location',
          success: false,
          error: 'Location permission denied. Please enter pickup manually.',
        );
      }

      // Phase 1b: last known OS position on mobile/desktop for immediate display
      if (!forceFresh && !kIsWeb && cachedLocation == null) {
        try {
          final last = await Geolocator.getLastKnownPosition();
          if (last != null) {
            final quickAddr = await _reverseGeocodeFast(last.latitude, last.longitude);
            final quickRes = LocationResult(
              label: quickAddr,
              latitude: last.latitude,
              longitude: last.longitude,
              accuracyMeters: last.accuracy,
              success: true,
            );
            onQuickResult?.call(quickRes);
          }
        } catch (_) {}
      }

      // Phase 2: fresh high-accuracy fix
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 6),
        ),
      );

      final address = await _reverseGeocodeFast(pos.latitude, pos.longitude);
      final result = LocationResult(
        label: address,
        latitude: pos.latitude,
        longitude: pos.longitude,
        accuracyMeters: pos.accuracy,
        success: true,
      );
      _cached = result;
      _cachedAt = DateTime.now();
      return result;
    } catch (e) {
      if (cachedLocation != null) {
        return cachedLocation!;
      }
      return const LocationResult(
        label: 'Current location',
        success: false,
        error: 'Could not detect a precise location quickly. Please enter pickup manually.',
      );
    }
  }

  /// Races street-level Nominatim (`zoom=18`) with fast BigDataCloud fallback.
  static Future<String> _reverseGeocodeFast(double lat, double lng) async {
    try {
      final nominatim = _fetchNominatimStreet(lat, lng);
      final bdc = _fetchBigDataCloud(lat, lng);

      // Prefer Nominatim street-level address if it responds quickly
      final nomResult = await nominatim.timeout(
        const Duration(milliseconds: 2800),
        onTimeout: () => '',
      );
      if (nomResult.isNotEmpty) return nomResult;

      final bdcResult = await bdc.timeout(
        const Duration(milliseconds: 2500),
        onTimeout: () => '',
      );
      if (bdcResult.isNotEmpty) return bdcResult;
    } catch (_) {}

    return '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
  }

  static Future<String> _fetchNominatimStreet(double lat, double lng) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$lat&lon=$lng&zoom=18&addressdetails=1',
      );
      final res = await http
          .get(
            uri,
            headers: const {'User-Agent': 'RhinoVoyageApp/1.0'},
          )
          .timeout(const Duration(seconds: 3));
      if (res.statusCode != 200) return '';

      final data = jsonDecode(res.body);
      final addr = data['address'];
      if (addr is Map<String, dynamic>) {
        final parts = <String>[];
        final specific = addr['road'] ??
            addr['amenity'] ??
            addr['building'] ??
            addr['neighbourhood'] ??
            addr['hamlet'];
        final area =
            addr['suburb'] ?? addr['village'] ?? addr['city_district'] ?? addr['town'];
        final city = addr['city'] ?? addr['town'] ?? addr['county'];

        if (specific != null && specific.toString().isNotEmpty) {
          parts.add(specific.toString());
        }
        if (area != null &&
            area.toString().isNotEmpty &&
            !parts.contains(area.toString())) {
          parts.add(area.toString());
        }
        if (city != null &&
            city.toString().isNotEmpty &&
            !parts.contains(city.toString()) &&
            parts.length < 3) {
          parts.add(city.toString());
        }
        if (parts.isNotEmpty) return parts.join(', ');
      }
      final display = data['display_name']?.toString() ?? '';
      if (display.isNotEmpty) {
        return display.split(',').take(3).map((s) => s.trim()).join(', ');
      }
    } catch (_) {}
    return '';
  }

  static Future<String> _fetchBigDataCloud(double lat, double lng) async {
    try {
      final uri = Uri.parse(
        'https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=$lat&longitude=$lng&localityLanguage=en',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 3));
      if (res.statusCode != 200) return '';

      final data = jsonDecode(res.body);
      final parts = <String>[];
      final locality = data['locality']?.toString() ?? '';
      final city = data['city']?.toString() ?? '';
      final state = data['principalSubdivision']?.toString() ?? '';

      if (locality.isNotEmpty) parts.add(locality);
      if (city.isNotEmpty && city != locality) parts.add(city);
      if (state.isNotEmpty && parts.length < 2) parts.add(state);
      return parts.join(', ');
    } catch (_) {}
    return '';
  }
}
