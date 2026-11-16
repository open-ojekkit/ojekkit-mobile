import 'package:latlong2/latlong.dart';

enum RideVehicle { motorbike, car }

class QuickPlace {
  const QuickPlace({
    required this.name,
    required this.distanceKm,
    required this.location,
  });

  final String name;
  final double distanceKm;
  final LatLng location;
}

class TripRecord {
  const TripRecord({
    required this.vehicle,
    required this.destination,
    required this.fare,
  });

  final RideVehicle vehicle;
  final String destination;
  final String fare;
}

class FleetMarker {
  const FleetMarker({required this.vehicle, required this.location});

  final RideVehicle vehicle;
  final LatLng location;
}

const pickupLocation = LatLng(-6.1525, 106.9001);

const quickPlaces = <QuickPlace>[
  QuickPlace(
    name: 'Mall Kelapa Gading',
    distanceKm: 3.4,
    location: LatLng(-6.1583, 106.9085),
  ),
  QuickPlace(
    name: 'Stasiun Gambir',
    distanceKm: 9.2,
    location: LatLng(-6.1767, 106.8306),
  ),
  QuickPlace(
    name: 'Grand Indonesia',
    distanceKm: 11.5,
    location: LatLng(-6.1952, 106.8208),
  ),
];

const mockFleet = <FleetMarker>[
  FleetMarker(vehicle: RideVehicle.motorbike, location: LatLng(-6.1508, 106.8982)),
  FleetMarker(vehicle: RideVehicle.motorbike, location: LatLng(-6.1544, 106.9024)),
  FleetMarker(vehicle: RideVehicle.car, location: LatLng(-6.1515, 106.9035)),
  FleetMarker(vehicle: RideVehicle.car, location: LatLng(-6.1552, 106.8975)),
];

int estimateFareIdr(double distanceKm, RideVehicle vehicle) {
  final base = vehicle == RideVehicle.motorbike ? 5000 : 12000;
  final perKm = vehicle == RideVehicle.motorbike ? 2500 : 4800;
  return ((base + distanceKm * perKm) / 500).round() * 500;
}

String formatIdr(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'Rp$buffer';
}
