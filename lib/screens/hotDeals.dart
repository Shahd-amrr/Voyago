import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/city.dart';
import '../models/country.dart';
import '../models/package.dart';
import '../cards/suggestionCard.dart';
import '../theme.dart';
import '../database/auth_provider.dart';

// Example tab content
class HotDeals extends StatelessWidget {
  final String tabName;
  const HotDeals({super.key, required this.tabName});

  final List<Map<String, String>> destinations = const [
    {
      "city": "Paris",
      "image":
          "https://a.storyblok.com/f/239725/4096x2731/c3337fde3a/01_fr_par_hero_eiffeltower.png/m/3840x2560",
    },
    {
      "city": "London",
      "image":
          "https://res.cloudinary.com/aenetworks/image/upload/c_fill,ar_2,w_3840,h_1920,g_auto/dpr_auto/f_auto/q_auto:eco/v1/topic-london-gettyimages-760251843-feature?_a=BAVAZGDX0",
    },
    {
      "city": "Tokyo",
      "image":
          "https://media.cntraveller.com/photos/6343df288d5d266e2e66f082/16:9/w_2560%2Cc_limit/tokyoGettyImages-1031467664.jpeg",
    },
  ];

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyMedium!.color;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final isAuthenticated = Provider.of<AuthProvider>(context).isAuthenticated;

    final suggestionDeal = Package(
      id: "sample-id",
      mainImage: "https://imageio.forbes.com/specials-images/imageserve/5fc3d3bb7d9e947b0a28891b/Pura-Ulun-Danu-Bratan-Temple-in-Bali--Indonesia-/960x0.jpg?format=jpg&width=960.jpg",
      name: "Tabanan Hotel",
      price: 500,
      days: 5,
      nights: 5,
  
      description: "Sample description",
      hotelOptions: const [],
      startDate: DateTime.now(),
      endDate: DateTime.now(),
      city: City(
        cityCode: "sc",
        cityID: "city-1",
        cityName: "Bali",
        countryID: "country-1",
      ),
      country: Country(
        countryID: "country-1",
        countryName: "Indonsia",
        countryCode: "SC",
      ),
      placesToVisit: const [],
      provider: "Intrips",
      reviews: const [],
      amenities: const [],
      imagesUrl: const [],
    );

    // Add some spacing before content
    return SingleChildScrollView(
      //padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),

          // Featured Card - this would be in each tab content
          SuggestionCard(
            id: "p3",
            type: "Package",
            image: suggestionDeal.mainImage,
            title: suggestionDeal.name,
            subTitle:
                "${suggestionDeal.city?.cityName ?? 'Unknown City'}, ${suggestionDeal.country?.countryName ?? 'Unknown Country'}",
          ),
          const SizedBox(height: 32),

          // Most Popular Destinations
          Text(
            "Most popular destinations",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 16),

          SizedBox(
            height: 130,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children:
                  destinations
                      .map(
                        (destination) => _destinationCard(
                          context,
                          destination["city"]!,
                          destination["image"]!,
                        ),
                      )
                      .toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8.0),
            child: ElevatedButton(
              onPressed: () {
                if (isAuthenticated) {
                  context.push('/customize');
                } else {
                  context.push('/profile');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.plum,
                foregroundColor: AppColors.smokyWhite,
                minimumSize: Size(double.infinity, 50),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Build your own trip',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _destinationCard(BuildContext context, String city, String imagePath) {
    return GestureDetector(
      onTap: () {
        context.push(
          '/search',
          extra: {
            'types': ['Hotel', 'Package', 'Property'],
            'searchQuery': city,
          },
        );
      },
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                imagePath,
                width: 120,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder:
                    (context, error, stackTrace) => Container(
                      height: 120,
                      width: 80,
                      color: AppColors.platinum,
                      child: const Icon(Icons.image, color: AppColors.fedora),
                    ),
              ),
            ),
            const SizedBox(height: 8),
            Text(city, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
