class CabPlatform {
  final String name;
  final double baseFare;
  final double perKmRate;

  CabPlatform({
    required this.name,
    required this.baseFare,
    required this.perKmRate,
  });
}

class PricingEngine {
  // Ye function smart price calculate karega
  static List<Map<String, dynamic>> calculatePrices(double distance) {
    double surgeMultiplier = _calculateSurge();

    List<CabPlatform> platforms = [
      CabPlatform(name: "Uber", baseFare: 40, perKmRate: 12),
      CabPlatform(name: "Ola", baseFare: 30, perKmRate: 11),
      CabPlatform(name: "Rapido", baseFare: 20, perKmRate: 9),
    ];

    List<Map<String, dynamic>> results = [];

    for (var platform in platforms) {
      double price =
          (platform.baseFare + (platform.perKmRate * distance)) *
          surgeMultiplier;

      results.add({"name": platform.name, "price": price.round()});
    }

    // Cheapest ko top pe lane ke liye sort
    results.sort((a, b) => a["price"].compareTo(b["price"]));

    return results;
  }

  // Smart surge logic
  static double _calculateSurge() {
    int hour = DateTime.now().hour;

    // Peak hours 8-10 AM & 6-9 PM
    if ((hour >= 8 && hour <= 10) || (hour >= 18 && hour <= 21)) {
      return 1.5;
    }

    return 1.0;
  }
}
