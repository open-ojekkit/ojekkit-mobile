import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class PlaceSuggestion {
  const PlaceSuggestion({
    required this.name,
    required this.subtitle,
    required this.location,
  });

  final String name;
  final String subtitle;
  final LatLng location;
}

abstract interface class GeocodingService {
  Future<List<PlaceSuggestion>> search(String query, {LatLng? bias});
  Future<String> reverse(LatLng point);
}

class PhotonGeocodingService implements GeocodingService {
  PhotonGeocodingService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<List<PlaceSuggestion>> search(String query, {LatLng? bias}) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    final params = <String, String>{
      'q': trimmed,
      'limit': '6',
      if (bias != null) ...{
        'lat': bias.latitude.toStringAsFixed(5),
        'lon': bias.longitude.toStringAsFixed(5),
      },
    };

    final uri = Uri.https('photon.komoot.io', '/api/', params);
    final response = await _client.get(uri).timeout(const Duration(seconds: 6));
    if (response.statusCode != 200) return const [];

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final features = (body['features'] as List<dynamic>? ?? const []);
    return features.map(_parseFeature).whereType<PlaceSuggestion>().toList();
  }

  @override
  Future<String> reverse(LatLng point) async {
    final uri = Uri.https('photon.komoot.io', '/reverse', {
      'lat': point.latitude.toStringAsFixed(6),
      'lon': point.longitude.toStringAsFixed(6),
    });

    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final features = (body['features'] as List<dynamic>? ?? const []);
        if (features.isNotEmpty) {
          final parsed = _parseFeature(features.first);
          if (parsed != null) return parsed.name;
        }
      }
    } catch (_) {
      // Fall back to formatted coordinates if offline or rate-limited.
    }

    return '${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}';
  }

  PlaceSuggestion? _parseFeature(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;
    final geometry = raw['geometry'] as Map<String, dynamic>?;
    final coords = geometry?['coordinates'] as List<dynamic>?;
    final props = raw['properties'] as Map<String, dynamic>?;
    if (coords == null || coords.length < 2 || props == null) return null;

    final lng = (coords[0] as num).toDouble();
    final lat = (coords[1] as num).toDouble();

    final name = _firstNonEmpty([
      props['name'] as String?,
      props['street'] as String?,
      props['district'] as String?,
      props['city'] as String?,
    ]);
    if (name == null) return null;

    final subtitleParts = <String>[
      if (props['street'] is String && props['street'] != name) props['street'] as String,
      if (props['district'] is String) props['district'] as String,
      if (props['city'] is String && props['city'] != name) props['city'] as String,
    ];

    return PlaceSuggestion(
      name: name,
      subtitle: subtitleParts.join(', '),
      location: LatLng(lat, lng),
    );
  }

  String? _firstNonEmpty(List<String?> values) {
    for (final v in values) {
      if (v != null && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }
}
