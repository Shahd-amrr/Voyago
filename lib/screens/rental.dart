import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../cards/propertyCard.dart';
import '../database/supabase_service.dart';
import '../models/rentalProperty.dart';

class RentalScreen extends StatefulWidget {
  const RentalScreen({super.key});

  @override
  State<RentalScreen> createState() => _RentalScreenState();
}

class _RentalScreenState extends State<RentalScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Property>>(
        future: SupabaseService().getProperties(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No properties available'));
          }

          final properties = snapshot.data!;

          return ListView.builder(
            itemCount: properties.length + 1,
            padding: const EdgeInsets.symmetric(vertical: 16),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6.0),
                  child: ElevatedButton(
                    onPressed: () {
                      context.push('/addRent');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.Plum,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      elevation: 15,
                      shadowColor: Colors.black.withOpacity(0.10),
                    ),
                    child: const Text(
                      'Add Rent',
                      style: TextStyle(
                        color: AppColors.SmokyWhite,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                );
              } else {
                final property = properties[index - 1];
                return PropertyCard(
                  id: property.id,
                  mainImage: property.mainImage,
                  name: property.name,
                  locationLink: property.locationLink,
                  price: property.price,
                  bathrooms: property.bathrooms,
                  bedrooms: property.bedrooms,
                  sleeps: property.sleeps,
                  rating: property.rating,
                  onTap: () {
                    context.push('/details/${property.id}/Property');
                  },
                );
              }
            },
          );
        },
      ),
    );
  }
}
