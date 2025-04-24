import 'package:flutter/material.dart';
import '../models/package.dart';
// Your theme colors here

class PackageCard extends StatelessWidget {
  final Package travelPackage;
  final Function()? onTap;

  const PackageCard({
    Key? key,
    required this.travelPackage,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Left side - Package details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Agency name
                    Text(
                      travelPackage.agencyName,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Destination
                    Text(
                      travelPackage.fullDestination,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Duration
                    Text(
                      travelPackage.duration,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Right side - Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  travelPackage.imageUrl,
                  width: 133,
                  height: 70,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 133,
                      height: 70,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported, color: Colors.grey),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

List<Package> dummyPackages = [
  Package(
    id: "p1",
    destination: "Bali",
    country: "Indonesia",
    imageUrl: "https://whitedeserttour.com/wp-content/uploads/2021/12/IMG_20211201_144023.jpg",
    days: 7,
    nights: 6,
    price: 1599.99,
    agencyName: "Paradise Travels",
    inclusions: ["Flights", "5-star Hotel", "Daily Breakfast"],
    itinerary: ["Day 1: Arrival", "Day 2: Beach Tour"],
  ),
  Package(
    id: "p2",
    destination: "Paris",
    country: "France",
    imageUrl: "https://ma.visamiddleeast.com/dam/VCOM/regional/cemea/generic-cemea/travel-with-visa/destinations/paris/marquee-travel-paris-800x450.jpg",
    days: 5,
    nights: 4,
    price: 2299.50,
    agencyName: "GoTripseg",
    inclusions: ["Cruise Tour", "Luxury Villa", "Airport Transfers"],
  ),
];

class PackagesScreen extends StatelessWidget {
  const PackagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: dummyPackages.length,
      itemBuilder: (context, index) => PackageCard(
        travelPackage: dummyPackages[index],
        onTap: () {
          // Handle package tap
        },
      ),
    );;
  }
}
