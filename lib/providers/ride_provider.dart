import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 🚗 Ride state model
class RideState {
  final String? pickupName;
  final String? dropName;

  final double? pickupLat;
  final double? pickupLng;

  final double? dropLat;
  final double? dropLng;

  final double? distance;
  final String? duration;
  final String? polyline;

  RideState({
    this.pickupName,
    this.dropName,
    this.pickupLat,
    this.pickupLng,
    this.dropLat,
    this.dropLng,
    this.distance,
    this.duration,
    this.polyline,
  });

  /// 🔄 copyWith for immutable update
  RideState copyWith({
    String? pickupName,
    String? dropName,
    double? pickupLat,
    double? pickupLng,
    double? dropLat,
    double? dropLng,
    double? distance,
    String? duration,
    String? polyline,
  }) {
    return RideState(
      pickupName: pickupName ?? this.pickupName,
      dropName: dropName ?? this.dropName,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      dropLat: dropLat ?? this.dropLat,
      dropLng: dropLng ?? this.dropLng,
      distance: distance ?? this.distance,
      duration: duration ?? this.duration,
      polyline: polyline ?? this.polyline,
    );
  }
}

/// 🚦 StateNotifier
class RideNotifier extends StateNotifier<RideState> {
  RideNotifier() : super(RideState());

  /// 🟢 Set Pickup
  void setPickup(String name, double lat, double lng) {
    state = state.copyWith(pickupName: name, pickupLat: lat, pickupLng: lng);
  }

  /// 🔴 Set Drop
  void setDrop(String name, double lat, double lng) {
    state = state.copyWith(dropName: name, dropLat: lat, dropLng: lng);
  }

  /// 📍 Set Route Info
  void setRoute({
    required double distance,
    required String duration,
    required String polyline,
  }) {
    state = state.copyWith(
      distance: distance,
      duration: duration,
      polyline: polyline,
    );
  }
}

/// 🔌 Riverpod Provider
final rideProvider = StateNotifierProvider<RideNotifier, RideState>(
  (ref) => RideNotifier(),
);
