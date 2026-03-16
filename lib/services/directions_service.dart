import 'dart:convert';
import 'package:http/http.dart' as http;

class DirectionsService {
  // Web API key use karna yaha
  final String apiKey = "AIzaSyBBFJWVGqD6JZRFYFaCYAhu2CRsLdMZyEI";

  Future<Map<String, dynamic>> getDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    final url =
        "https://maps.googleapis.com/maps/api/directions/json"
        "?origin=$originLat,$originLng"
        "&destination=$destLat,$destLng"
        "&key=$apiKey";

    final response = await http.get(Uri.parse(url));

    final data = jsonDecode(response.body);

    if (data['status'] != "OK") {
      throw Exception("Directions API Error");
    }

    final route = data['routes'][0];
    final leg = route['legs'][0];

    // Distance in meters
    final distanceMeters = leg['distance']['value'];

    // Duration text
    final durationText = leg['duration']['text'];

    // Polyline encoded string
    final polyline = route['overview_polyline']['points'];

    return {
      "distance": distanceMeters / 1000, // km
      "duration": durationText,
      "polyline": polyline,
    };
  }
}
