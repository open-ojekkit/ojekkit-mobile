import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RouteResult {
  const RouteResult({
    required this.points,
    required this.distanceKm,
    required this.durationMinutes,
  });

  final List<LatLng> points;
  final double distanceKm;
  final int durationMinutes;
}

abstract interface class RoutingService {
  Future<RouteResult> route(LatLng pickup, LatLng destination);
}

class OsrmRoutingService implements RoutingService {
  OsrmRoutingService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _distance = Distance();

  @override
  Future<RouteResult> route(LatLng pickup, LatLng destination) async {
    final path =
        '/route/v1/driving/${pickup.longitude},${pickup.latitude};${destination.longitude},${destination.latitude}';
    final uri = Uri.https('router.project-osrm.org', path, {
      'overview': 'full',
      'geometries': 'geojson',
    });

    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final routes = body['routes'] as List<dynamic>?;
        if (routes != null && routes.isNotEmpty) {
          final first = routes.first as Map<String, dynamic>;
          final distanceMeters = (first['distance'] as num).toDouble();
          final durationSeconds = (first['duration'] as num).toDouble();
          final geometry = first['geometry'] as Map<String, dynamic>;
          final coords = geometry['coordinates'] as List<dynamic>;
          final points = coords
              .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
              .toList();

          return RouteResult(
            points: points.isNotEmpty ? points : [pickup, destination],
            distanceKm: double.parse((distanceMeters / 1000).toStringAsFixed(1)),
            durationMinutes: (durationSeconds / 60).ceil().clamp(1, 999),
          );
        }
      }
    } catch (_) {
      // Fall back to straight-line Haversine distance when offline or rate-limited.
    }

    final meters = _distance.as(LengthUnit.Meter, pickup, destination);
    final km = double.parse((meters / 1000).toStringAsFixed(1));
    return RouteResult(
      points: [pickup, destination],
      distanceKm: km,
      durationMinutes: (km * 3).ceil().clamp(2, 999),
    );
  }
}
