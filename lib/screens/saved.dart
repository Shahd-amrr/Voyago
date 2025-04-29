import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../database/dummyData.dart';
import '../cards/hotelCard.dart';
import '../cards/packageCard.dart';
import '../cards/propertyCard.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Filter favorite items
    final favoritePackages =
        DummyData.dummyPackages.where((p) => p.isFavorite).toList();
    final favoriteHotels =
        DummyData.dummyHotels.where((p) => p.isFavorite).toList();
    final favoriteRentals =
        DummyData.dummyProperties.where((p) => p.isFavorite).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          children: [
            const Text(
              'Saved',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            if (favoritePackages.isNotEmpty) ...[
              // Packages
              _buildSectionTitle('Packages'),
              const SizedBox(height: 12),
              ...favoritePackages.map(
                (pkg) => PackageCard(
                  id: pkg.id,
                  image: pkg.mainImage,
                  title: pkg.title,
                  top: pkg.provider,
                  buttom: pkg.duration,
                  onTap: () {
                    context.push('/details/${pkg.id}/Package');
                  },
                ),
              ),
              const SizedBox(height: 32),
            ],

            if (favoriteHotels.isNotEmpty) ...[
              // Hotels
              _buildSectionTitle('Hotels'),
              const SizedBox(height: 12),
              ...favoriteHotels.map(
                (hotel) => HotelCard(
                  id: hotel.id,
                  image: hotel.mainImage,
                  rating: hotel.rating,
                  title: hotel.title,
                  subTitle: hotel.address(),
                  onTap: () {
                    // Add tap handling if needed
                    context.push('/details/${hotel.id}/Hotel');
                  },
                ),
              ),
              const SizedBox(height: 32),
            ],

            if (favoriteRentals.isNotEmpty) ...[
              // Rentals
              _buildSectionTitle('Rentals'),
              const SizedBox(height: 12),
              ...favoriteRentals.map(
                (rental) => PropertyCard(
                  property: rental,
                  onTap: () {
                    // Handle property tap
                    context.push('/details/${rental.id}/Property');
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Colors.purple,
      ),
    );
  }
}
