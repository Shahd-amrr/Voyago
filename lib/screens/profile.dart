import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../models/detailItem.dart'; // <-- Use the generic interface
import '../models/package.dart';
import '../models/review.dart';
import '../models/hotel.dart';
import '../models/RentalProperty.dart';
import '../cards/packageCard.dart';
import '../cards/hotelCard.dart';
import '../cards/propertyCard.dart';
import '../database/dummyData.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy data for demonstration
    final recentTrips = DummyData.dummyPackages.take(2).toList();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Profile',
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/settings'),
                    child: Icon(
                      Icons.settings,
                      color: Colors.purple[200],
                      size: 36,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Avatar
              Center(
                child: CircleAvatar(
                  radius: 70,
                  backgroundColor: Colors.grey[200],
                  child: Icon(Icons.person, size: 80, color: Colors.grey[400]),
                ),
              ),
              const SizedBox(height: 24),
              // Rent & Edit Profile
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => context.push('/myRents'),
                    child: Column(
                      children: [
                        Icon(Icons.storefront, color: Colors.purple[300]),
                        const SizedBox(height: 4),
                        Text(
                          'Rent',
                          style: TextStyle(color: Colors.purple[300]),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 32,
                    width: 1,
                    color: Colors.grey[300],
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/editProfile'),
                    child: Column(
                      children: [
                        Icon(Icons.edit, color: Colors.purple[300]),
                        const SizedBox(height: 4),
                        Text(
                          'Edit Profile',
                          style: TextStyle(color: Colors.purple[300]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Divider(thickness: 1, color: Colors.grey[300]),
              const SizedBox(height: 16),
              // Recent Trips
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recent Trips',
                      style: TextStyle(
                        color: Colors.purple,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...recentTrips.map(
                      (trip) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Builder(
                          builder: (context) {
                            if (trip is Package) {
                              return PackageCard(
                                id: trip.id,
                                image: trip.mainImage,
                                title: trip.middle,
                                top: trip.top,
                                buttom: trip.buttom,
                                onTap: () {
                                  context.push('/details/${trip.id}/Package');
                                },
                              );
                            } else if (trip is Hotel) {
                              return HotelCard(
                                id: trip.id,
                                image: trip.mainImage,
                                title: trip.name,
                                location: trip.location,
                                rating: trip.rating,
                                onTap: () {
                                  context.push('/details/${trip.id}/Hotel');
                                },
                              );
                            } else if (trip is Property) {
                              return PropertyCard(
                                id: trip.id,
                                image: trip.mainImage,
                                title: trip.name,
                                location: trip.location,
                                price: trip.price,
                                onTap: () {
                                  context.push('/details/${trip.id}/Property');
                                },
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Rewards
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Rewards',
                      style: TextStyle(
                        color: Colors.purple,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Trips completed: 2',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          'Trips completed: 2',
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  final String company;
  final String destination;
  final String price;
  final String imageUrl;

  const _TripCard({
    required this.company,
    required this.destination,
    required this.price,
    required this.imageUrl,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    company,
                    style: TextStyle(color: Colors.grey[600], fontSize: 15),
                  ),
                  Text(
                    destination,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  Text(
                    'From $price',
                    style: TextStyle(color: Colors.grey[600], fontSize: 15),
                  ),
                ],
              ),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              imageUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}
