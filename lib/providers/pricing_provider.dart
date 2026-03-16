import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ride_provider.dart';
import 'dart:math';

/// 💰 Pricing Provider
/// Ride distance ke basis pe auto calculate karega

final pricingProvider = Provider<Map<String, double>>((ref) {
  final ride = ref.watch(rideProvider);

  // Agar pickup ya drop select nahi hua hai
  if (ride.pickupLat == null ||
      ride.pickupLng == null ||
      ride.dropLat == null ||
      ride.dropLng == null) {
    return {};
  }

  // Distance calculate karo
  final distance = _calculateDistance(
    ride.pickupLat!,
    ride.pickupLng!,
    ride.dropLat!,
    ride.dropLng!,
  );

  /// Base pricing logic (Dummy)
  return {
    'Uber': 20 * distance + 50,
    'Ola': 18 * distance + 40,
    'Rapido': 15 * distance + 30,
  };
});

double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  const double R = 6371; // Earth radius in KM

  final dLat = (lat2 - lat1) * (pi / 180);
  final dLon = (lon2 - lon1) * (pi / 180);

  final a =
      sin(dLat / 2) * sin(dLat / 2) +
      cos(lat1 * (pi / 180)) *
          cos(lat2 * (pi / 180)) *
          sin(dLon / 2) *
          sin(dLon / 2);

  final c = 2 * atan2(sqrt(a), sqrt(1 - a));

  return R * c;
}
