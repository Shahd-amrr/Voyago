import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/package.dart';
import '../cards/packageCard.dart';

List<Package> dummyPackages = [
  Package(
    id: "p1",
    destination: "Bali",
    country: "Indonesia",
    imageUrl:
        "https://whitedeserttour.com/wp-content/uploads/2021/12/IMG_20211201_144023.jpg",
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
    imageUrl:
        "https://ma.visamiddleeast.com/dam/VCOM/regional/cemea/generic-cemea/travel-with-visa/destinations/paris/marquee-travel-paris-800x450.jpg",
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
      padding: const EdgeInsets.symmetric(vertical: 16),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: dummyPackages.length,
      itemBuilder:
          (context, index) => PackageCard(
            travelPackage: dummyPackages[index],
            onTap: () {
              context.push('/packageDetails/${dummyPackages[index].id}');
            },
          ),
    );
  }
}
