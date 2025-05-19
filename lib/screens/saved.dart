import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../database/auth_provider.dart';
import '../database/supabase_service.dart';
import '../cards/hotelCard.dart';
import '../cards/packageCard.dart';
import '../cards/propertyCard.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  Future<void> _saveToPrefs(String key, dynamic data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(data));
  }

  Future<dynamic> _getFromPrefs(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(key);
    return data != null ? jsonDecode(data) : [];
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder(
          future: Future.wait([
            if (authProvider.isAuthenticated)
              SupabaseService()
                  .getSavedPackages(authProvider.user!.userID)
                  .then((packages) {
                    _saveToPrefs('saved_packages', packages);
                    return packages;
                  })
                  .catchError((error) => _getFromPrefs('saved_packages'))
            else
              _getFromPrefs('saved_packages'),

            if (authProvider.isAuthenticated)
              SupabaseService()
                  .getSavedHotels(authProvider.user!.userID)
                  .then((hotels) {
                    _saveToPrefs('saved_hotels', hotels);
                    return hotels;
                  })
                  .catchError((error) => _getFromPrefs('saved_hotels'))
            else
              _getFromPrefs('saved_hotels'),

            if (authProvider.isAuthenticated)
              SupabaseService()
                  .getSavedRentalProperties(authProvider.user!.userID)
                  .then((rentals) {
                    _saveToPrefs('saved_rentals', rentals);
                    return rentals;
                  })
                  .catchError((error) => _getFromPrefs('saved_rentals'))
            else
              _getFromPrefs('saved_rentals'),
          ]),
          builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final favoritePackages = snapshot.data![0];
            final favoriteHotels = snapshot.data![1];
            final favoriteRentals = snapshot.data![2];

            if (favoritePackages.isEmpty &&
                favoriteHotels.isEmpty &&
                favoriteRentals.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Saved',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'No Saved Facilities',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView(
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
                    (pkg) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: PackageCard(
                        id: pkg.id,
                        image: pkg.mainImage,
                        title: pkg.name,
                        top: pkg.provider,
                        buttom: pkg.duration,
                        onTap: () {
                          context.push('/details/${pkg.id}/Package');
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],

                if (favoriteHotels.isNotEmpty) ...[
                  // Hotels
                  _buildSectionTitle('Hotels'),
                  const SizedBox(height: 12),
                  ...favoriteHotels.map(
                    (hotel) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: HotelCard(
                        id: hotel.id,
                        image: hotel.mainImage,
                        rating: hotel.rating,
                        title: hotel.name,
                        subTitle: hotel.address,
                        onTap: () {
                          context.push('/details/${hotel.id}/Hotel');
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],

                if (favoriteRentals.isNotEmpty) ...[
                  // Rentals
                  _buildSectionTitle('Rentals'),
                  const SizedBox(height: 12),
                  ...favoriteRentals.map(
                    (rental) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: PropertyCard(
                        id: rental.id,
                        mainImage: rental.mainImage,
                        name: rental.name,
                        locationLink: rental.locationLink,
                        price: rental.price,
                        bathrooms: rental.bathrooms,
                        bedrooms: rental.bedrooms,
                        sleeps: rental.sleeps,
                        rating: rental.rating,
                        onTap: () {
                          context.push('/details/${rental.id}/Property');
                        },
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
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
