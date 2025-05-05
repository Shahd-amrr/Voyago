import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TransportationResultScreen extends StatelessWidget {
  final List<String> selectedTransport;

  const TransportationResultScreen({super.key, required this.selectedTransport});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Transportation",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (selectedTransport.contains("Flight")) ...[
              const SectionTitle(title: "Flights"),
              const TransportCard(
                logo: 'assets/emirates.svg',
                title: "Emirates Air",
                time: "7:30 PM - 12:40 AM",
                route: "CAI - IST",
                duration: "3h 10m",
                stops: "Nonstop",
                price: "375.00\$",
              ),
              const SizedBox(height: 20),
            ],
            if (selectedTransport.contains("Train")) ...[
              const SectionTitle(title: "Train"),
              const TransportCard(
                icon: Icons.train,
                title: "Amtrak",
                time: "9:45 AM - 3:00 PM",
                route: "CAI - ALX",
                duration: "3h 15m",
                stops: "Nonstop",
                price: "175.00LE",
              ),
              const SizedBox(height: 20),
            ],
            if (selectedTransport.contains("Bus")) ...[
              const SectionTitle(title: "Bus"),
              const TransportCard(
                icon: Icons.directions_bus,
                title: "GoBus",
                time: "8:10 AM - 10:25 AM",
                route: "CAI - Dahab",
                duration: "12h 15m",
                stops: "3 Rests",
                price: "600.00LE",
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Color(0xffB57DB0),
      ),
    );
  }
}

class TransportCard extends StatelessWidget {
  final String title;
  final String time;
  final String route;
  final String duration;
  final String stops;
  final String price;
  final String? logo;
  final IconData? icon;

  const TransportCard({
    super.key,
    required this.title,
    required this.time,
    required this.route,
    required this.duration,
    required this.stops,
    required this.price,
    this.logo,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            logo != null
                ? SvgPicture.asset(
                    logo!,
                    height: 60,
                    width: 60,
                    fit: BoxFit.contain,
                  )
                : Icon(icon, size: 40, color: Colors.black87),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(time,
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text(route),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(duration),
                      const SizedBox(width: 10),
                      Text(stops, style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Text(price,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xffB57DB0),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                  ),
                  onPressed: () {
                    // Handle booking
                  },
                  child: const Text(
                    "Book",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
