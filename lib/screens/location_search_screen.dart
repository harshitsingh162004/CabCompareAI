import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../providers/ride_provider.dart';

class LocationSearchScreen extends ConsumerStatefulWidget {
  final bool isPickup;

  const LocationSearchScreen({super.key, required this.isPickup});

  @override
  ConsumerState<LocationSearchScreen> createState() =>
      _LocationSearchScreenState();
}

class _LocationSearchScreenState extends ConsumerState<LocationSearchScreen> {
  final TextEditingController _controller = TextEditingController();

  GoogleMapController? mapController;

  /// Current center position of map
  LatLng currentPosition = const LatLng(28.6139, 77.2090);

  List predictions = [];

  final String apiKey = "AIzaSyBBFJWVGqD6JZRFYFaCYAhu2CRsLdMZyEI";

  /// 🔍 Google Autocomplete Call
  Future<void> searchPlaces(String input) async {
    if (input.isEmpty) return;

    final url =
        "https://maps.googleapis.com/maps/api/place/autocomplete/json"
        "?input=$input"
        "&key=$apiKey";

    print("API URL: $url");

    final response = await http.get(Uri.parse(url));

    print("Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");

    final data = jsonDecode(response.body);

    setState(() {
      predictions = data['predictions'];
    });
  }

  /// 📍 Move map to selected suggestion
  Future<void> getPlaceDetails(String placeId) async {
    final url =
        "https://maps.googleapis.com/maps/api/place/details/json"
        "?place_id=$placeId"
        "&key=$apiKey";

    final response = await http.get(Uri.parse(url));
    final data = jsonDecode(response.body);

    final location = data['result']['geometry']['location'];

    final lat = location['lat'];
    final lng = location['lng'];

    currentPosition = LatLng(lat, lng);

    // Map camera animate karega
    mapController?.animateCamera(CameraUpdate.newLatLng(currentPosition));

    setState(() {
      predictions = [];
      _controller.clear();
    });
  }

  /// ✅ Confirm Location Button
  void confirmLocation() {
    if (widget.isPickup) {
      ref
          .read(rideProvider.notifier)
          .setPickup(
            "Selected Location",
            currentPosition.latitude,
            currentPosition.longitude,
          );
    } else {
      ref
          .read(rideProvider.notifier)
          .setDrop(
            "Selected Location",
            currentPosition.latitude,
            currentPosition.longitude,
          );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// 🗺 Google Map Background
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: currentPosition,
              zoom: 15,
            ),
            onMapCreated: (controller) {
              mapController = controller;
            },
            onCameraMove: (position) {
              // Map move hoga to center lat/lng update hoga
              currentPosition = position.target;
            },
            myLocationEnabled: true,
          ),

          /// 🔍 Search Box Top
          Positioned(
            top: 50,
            left: 16,
            right: 16,
            child: Material(
              elevation: 5,
              borderRadius: BorderRadius.circular(14),
              child: TextField(
                controller: _controller,
                onChanged: searchPlaces,
                decoration: const InputDecoration(
                  hintText: "Search location...",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
              ),
            ),
          ),

          /// 📍 Center Pin (Fixed)
          const Center(
            child: Icon(Icons.location_pin, size: 40, color: Colors.red),
          ),

          /// 📋 Suggestions List
          if (predictions.isNotEmpty)
            Positioned(
              top: 120,
              left: 16,
              right: 16,
              child: Container(
                height: 250,
                color: Colors.white,
                child: ListView.builder(
                  itemCount: predictions.length,
                  itemBuilder: (context, index) {
                    final place = predictions[index];

                    return ListTile(
                      title: Text(place['description']),
                      onTap: () {
                        getPlaceDetails(place['place_id']);
                      },
                    );
                  },
                ),
              ),
            ),

          /// ✅ Confirm Button
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: confirmLocation,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
              child: Text(widget.isPickup ? "Confirm Pickup" : "Confirm Drop"),
            ),
          ),
        ],
      ),
    );
  }
}
