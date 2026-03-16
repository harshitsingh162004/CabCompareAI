import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../providers/ride_provider.dart';
import '../services/directions_service.dart';
import 'location_search_screen.dart';
import 'compare_screen.dart';

class RideFormScreen extends ConsumerStatefulWidget {
  const RideFormScreen({super.key});

  @override
  ConsumerState<RideFormScreen> createState() => _RideFormScreenState();
}

class _RideFormScreenState extends ConsumerState<RideFormScreen> {
  Set<Polyline> polylines = {};
  GoogleMapController? mapController;

  /// 🔥 Route calculate karega jab dono locations select ho
  Future<void> calculateRoute() async {
    final ride = ref.read(rideProvider);

    if (ride.pickupLat != null &&
        ride.pickupLng != null &&
        ride.dropLat != null &&
        ride.dropLng != null) {
      final service = DirectionsService();

      final result = await service.getDirections(
        originLat: ride.pickupLat!,
        originLng: ride.pickupLng!,
        destLat: ride.dropLat!,
        destLng: ride.dropLng!,
      );

      /// Riverpod state update
      ref
          .read(rideProvider.notifier)
          .setRoute(
            distance: result['distance'],
            duration: result['duration'],
            polyline: result['polyline'],
          );

      drawPolyline(result['polyline']);

      /// 🔥 Camera auto fit between pickup & drop
      if (mapController != null) {
        LatLngBounds bounds = LatLngBounds(
          southwest: LatLng(
            ride.pickupLat! < ride.dropLat! ? ride.pickupLat! : ride.dropLat!,
            ride.pickupLng! < ride.dropLng! ? ride.pickupLng! : ride.dropLng!,
          ),
          northeast: LatLng(
            ride.pickupLat! > ride.dropLat! ? ride.pickupLat! : ride.dropLat!,
            ride.pickupLng! > ride.dropLng! ? ride.pickupLng! : ride.dropLng!,
          ),
        );

        mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
      }
    }
  }

  /// 🔵 Polyline draw karega
  void drawPolyline(String encodedPolyline) {
    final points = decodePolyline(encodedPolyline);

    setState(() {
      polylines = {
        Polyline(
          polylineId: const PolylineId("route"),
          points: points,
          color: Colors.blue,
          width: 6,
        ),
      };
    });
  }

  /// 🔓 Google encoded polyline decode
  List<LatLng> decodePolyline(String encoded) {
    List<LatLng> poly = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      poly.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return poly;
  }

  @override
  Widget build(BuildContext context) {
    final ride = ref.watch(rideProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Plan Your Ride")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// 🟢 Pickup Box
            InkWell(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LocationSearchScreen(isPickup: true),
                  ),
                );
                calculateRoute(); // 🔥 return ke baad calculate
              },
              child: locationBox(
                icon: Icons.circle,
                color: Colors.green,
                text: ride.pickupName ?? "Select Pickup Location",
              ),
            ),

            const SizedBox(height: 16),

            /// 🔴 Drop Box
            InkWell(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LocationSearchScreen(isPickup: false),
                  ),
                );
                calculateRoute();
              },
              child: locationBox(
                icon: Icons.location_on,
                color: Colors.red,
                text: ride.dropName ?? "Select Drop Location",
              ),
            ),

            const SizedBox(height: 20),

            /// 🗺 MAP
            if (ride.pickupLat != null && ride.dropLat != null)
              Expanded(
                child: GoogleMap(
                  onMapCreated: (controller) {
                    mapController = controller;
                  },
                  initialCameraPosition: CameraPosition(
                    target: LatLng(ride.pickupLat!, ride.pickupLng!),
                    zoom: 13,
                  ),
                  markers: {
                    /// 🟢 Green pickup marker
                    Marker(
                      markerId: const MarkerId("pickup"),
                      position: LatLng(ride.pickupLat!, ride.pickupLng!),
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueGreen,
                      ),
                    ),

                    /// 🔴 Red drop marker
                    Marker(
                      markerId: const MarkerId("drop"),
                      position: LatLng(ride.dropLat!, ride.dropLng!),
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueRed,
                      ),
                    ),
                  },
                  polylines: polylines,
                ),
              ),

            /// 📊 Distance + ETA Card
            if (ride.distance != null)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.route, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(
                      "${ride.distance!.toStringAsFixed(2)} km",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 15),
                    const Icon(Icons.access_time, color: Colors.orange),
                    const SizedBox(width: 8),
                    Text(
                      ride.duration ?? "",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

            /// 🚕 Compare Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    ride.distance == null
                        ? null
                        : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CompareScreen(),
                            ),
                          );
                        },
                child: const Text("Compare"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 📦 Reusable location box widget
  Widget locationBox({
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }
}
