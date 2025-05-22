import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../cards/suggestionCard.dart';
import '../models/package.dart';

class SuggestionScreen extends StatelessWidget {
  const SuggestionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // In a real app, this would be fetched based on user preferences
    // For now, we'll create a mock similar package
    final similarPackage = Package(
      id: "",
      mainImage: "",
      price: 500,
      city: "",
      country: "",
      days: 5,
      nights: 5,
      hotelOptions: [],
      startDate: DateTime.now(),
      endDate: DateTime.now(),
      destinationCity: '',
      destinationCountry: "",
    ); // Example package

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with back button
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, size: 24),
                  ),
                  const Expanded(
                    child: Text(
                      'Customization',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 24), // Balance the back button
                ],
              ),
              const SizedBox(height: 24),

              // Most Similar Package heading
              const Text(
                'Most Similar Package',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              SuggestionCard(
                image: similarPackage.mainImage,
                id: similarPackage.id,
                title: similarPackage.name,
                subTitle: similarPackage.address,
              ),

              const SizedBox(height: 16),

              // Custom trip button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to full customization screen
                    String title = "New Trip Request Recieved!";
                    String subTitle =
                        "All Set!, Someone will contact you shortly.";
                    context.push('/done/$title/$subTitle');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple[500],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'No I want my own Trip',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
