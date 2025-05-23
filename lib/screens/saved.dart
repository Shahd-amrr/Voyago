import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  Future<void> _saveToPrefs(String key, List<String> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, data);
  }

  Future<List<String>> _getFromPrefs(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key) ?? [];
  }

  Future<List<dynamic>> _getSavedItems() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Get local saved IDs first
    final localPackageIds = await _getFromPrefs('saved_packages');
    final localHotelIds = await _getFromPrefs('saved_hotel');
    final localRentalIds = await _getFromPrefs('saved_rentals');

    if (authProvider.isAuthenticated) {
      try {
        // Get items from database
        final savedPackages = await SupabaseService().getSavedPackages(
          authProvider.user!.userID,
        );
        final savedHotels = await SupabaseService().getSavedHotels(
          authProvider.user!.userID,
        );
        final savedRentals = await SupabaseService().getSavedRentalProperties(
          authProvider.user!.userID,
        );

        // Sync local IDs with database
        // Add any local IDs that aren't in the database
        for (final id in localPackageIds) {
          if (!savedPackages.any((p) => p.id == id)) {
            try {
              await SupabaseService().saveItem(authProvider.user!.userID, id);
            } catch (e) {
              print('Error syncing package $id: $e');
            }
          }
        }
        for (final id in localHotelIds) {
          if (!savedHotels.any((h) => h.id == id)) {
            try {
              await SupabaseService().saveItem(authProvider.user!.userID, id);
            } catch (e) {
              print('Error syncing hotel $id: $e');
            }
          }
        }
        for (final id in localRentalIds) {
          if (!savedRentals.any((r) => r.id == id)) {
            try {
              await SupabaseService().saveItem(authProvider.user!.userID, id);
            } catch (e) {
              print('Error syncing rental $id: $e');
            }
          }
        }

        // Get updated list after sync
        final updatedPackages = await SupabaseService().getSavedPackages(
          authProvider.user!.userID,
        );
        final updatedHotels = await SupabaseService().getSavedHotels(
          authProvider.user!.userID,
        );
        final updatedRentals = await SupabaseService().getSavedRentalProperties(
          authProvider.user!.userID,
        );

        // Update local storage
        await _saveToPrefs(
          'saved_packages',
          updatedPackages.map((p) => p.id).toList(),
        );
        await _saveToPrefs(
          'saved_hotel',
          updatedHotels.map((h) => h.id).toList(),
        );
        await _saveToPrefs(
          'saved_rentals',
          updatedRentals.map((r) => r.id).toList(),
        );

        return [updatedPackages, updatedHotels, updatedRentals];
      } catch (e) {
        print('Error fetching saved items: $e');
        // Fallback to local storage
        final savedPackages = await Future.wait(
          localPackageIds.map((id) => SupabaseService().getPackage(id)),
        );
        final savedHotels = await Future.wait(
          localHotelIds.map((id) => SupabaseService().getHotel(id)),
        );
        final savedRentals = await Future.wait(
          localRentalIds.map((id) => SupabaseService().getProperty(id)),
        );

        return [savedPackages, savedHotels, savedRentals];
      }
    } else {
      // For non-authenticated users, only use local storage
      final savedPackages = await Future.wait(
        localPackageIds.map((id) => SupabaseService().getPackage(id)),
      );
      final savedHotels = await Future.wait(
        localHotelIds.map((id) => SupabaseService().getHotel(id)),
      );
      final savedRentals = await Future.wait(
        localRentalIds.map((id) => SupabaseService().getProperty(id)),
      );

      return [savedPackages, savedHotels, savedRentals];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder(
          future: _getSavedItems(),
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
                        buttom: '${pkg.days} days/${pkg.nights} nights',
                        onTap: () {
                          context.push('/details/${pkg.id}/Package');
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],

                if (favoriteHotels.isNotEmpty) ...[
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
