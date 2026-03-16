import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/ride_provider.dart';
import '../providers/pricing_provider.dart';

class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ride = ref.watch(rideProvider);
    final fares = ref.watch(pricingProvider);

    /// 🔍 Cheapest ride find karna
    String? cheapest;
    if (fares.isNotEmpty) {
      cheapest = fares.entries.reduce((a, b) => a.value < b.value ? a : b).key;
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Compare Rides")),
      body:
          fares.isEmpty
              ? const Center(child: Text("Select pickup & drop first"))
              : Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 📍 Location Info
                    Text(
                      "From: ${ride.pickupName ?? "Not selected"}",
                      style: const TextStyle(fontSize: 16),
                    ),

                    Text(
                      "To: ${ride.dropName ?? "Not selected"}",
                      style: const TextStyle(fontSize: 16),
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      "Available Options",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// 🏎️ Ride Cards
                    ...fares.entries.map((entry) {
                      return RideCard(
                        name: entry.key,
                        price: entry.value,
                        isCheapest: entry.key == cheapest,
                      );
                    }).toList(),
                  ],
                ),
              ),
    );
  }
}

/// 🚗 Premium Ride Card
class RideCard extends StatelessWidget {
  final String name;
  final double price;
  final bool isCheapest;

  const RideCard({
    super.key,
    required this.name,
    required this.price,
    required this.isCheapest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCheapest ? Colors.green : Colors.grey.shade300,
          width: isCheapest ? 2 : 1,
        ),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Row(
        children: [
          /// 🚕 Logo Icon
          CircleAvatar(
            backgroundColor: Colors.grey.shade100,
            child: Text(
              name[0],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(width: 15),

          /// 🚗 Ride Name
          Expanded(
            child: Text(
              name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          /// 💰 Price
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "₹${price.toStringAsFixed(0)}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              if (isCheapest)
                const Text(
                  "Cheapest",
                  style: TextStyle(color: Colors.green, fontSize: 12),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
