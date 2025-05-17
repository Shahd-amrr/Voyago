import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../cards/propertyCard.dart';
import '../database/dummyData.dart';

class RentalScreen extends StatelessWidget {
  const RentalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        itemCount:
            DummyData.dummyProperties.length +
            1, // +1 for the button at the top
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemBuilder: (context, index) {
          if (index == 0) {
            // The "Add Rent" button as the first item
            return Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: ElevatedButton(
                onPressed: () {
                  // Handle add rent tap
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
            final property =
                DummyData.dummyProperties[index -
                    1]; // adjust for button at index 0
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
                // Handle property tap
                context.push('/details/${property.id}/Property');
              },
            );
          }
        },
      ),
    );
  }
}
