import 'package:flutter/material.dart';
import '../theme.dart';
import '../models/RentalProperty.dart';
import 'package:url_launcher/url_launcher.dart';
import '../functions/chooseIcon.dart';

class PropertyCard extends StatelessWidget {
  final Property property;
  final Function()? onTap;

  const PropertyCard({Key? key, required this.property, this.onTap})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color:AppColors.SmokyWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image + Stars
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 130),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        property.imageUrl,
                        width: 120,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 120,
                            height: 100,
                            color: AppColors.Platinum,
                            child: const Icon(
                              Icons.image_not_supported,
                              color: AppColors.Fedora,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        return chooseIcon(
                          'star',
                          property.rating,
                          index: index,
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Property Details + Price
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            chooseIcon('bed', property.bedrooms),
                            const SizedBox(width: 4),
                            Text('${property.bedrooms} Bedroom'),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            chooseIcon('people', property.sleeps),
                            const SizedBox(width: 4),
                            Text('Sleeps ${property.sleeps}'),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            chooseIcon('bathroom', property.bathrooms),
                            const SizedBox(width: 4),
                            Text('${property.bathrooms} Bathroom'),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final url =
                            'https://maps.google.com/?q=${property.location}';
                        if (await canLaunch(url)) {
                          await launch(url);
                        }
                      },
                      child: Row(
                        children: [
                          chooseIcon('location', property.location),
                          const SizedBox(width: 4),
                          Text(
                            'View on Maps',
                            style: TextStyle(
                              color: AppColors.Plum,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${property.price.toStringAsFixed(2)}\$',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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

final List<Property> properties = [
  Property(
    id: "1",
    title: "Private Room in apartment Luxury, Clean...",
    bedrooms: 1,
    sleeps: 2,
    bathrooms: 1,
    price: 300.00,
    imageUrl: "https://cf.bstatic.com/xdata/images/hotel/max1024x768/197661960.jpg?k=d3bfc41559cec51cebde94f8f81d35e691b6eb487743bce63d74c564c50e5cb0&o=&hp=1",
    rating: 4.5,
    location: "DreamPark",
    //location: "123 Luxury Street, City",
  ),
  Property(
    id: "2",
    title: "Waterfront Penthouse Apt. with a Stunning View...",
    bedrooms: 4,
    sleeps: 10,
    bathrooms: 2,
    price: 500.13,
    imageUrl: "https://example.com/penthouse.jpg",
    rating: 4.8,
    location: "456 Ocean Avenue, City",
  ),
  Property(
    id: "3",
    title: "Stunning! 5- 4 BR-Oceanfront-Apartment...",
    bedrooms: 4,
    sleeps: 10,
    bathrooms: 2,
    price: 300.60,
    imageUrl: "https://media.vrbo.com/lodging/39000000/38750000/38743700/38743669/d414c0fe.jpg?impolicy=resizecrop&rw=575&rh=575&ra=fill",
    rating: 4.2,
    location: "456 Ocean Avenue, City",
  ),
];

class RentalScreen extends StatelessWidget {
  const RentalScreen({super.key});

@override
Widget build(BuildContext context) {
  return Scaffold(
    body: ListView.builder(
      itemCount: properties.length + 1, // +1 for the button at the top
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        if (index == 0) {
          // The "Add Rent" button as the first item
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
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
          final property = properties[index - 1]; // adjust for button at index 0
          return PropertyCard(
            property: property,
            onTap: () {
              // Handle property tap
            },
          );
        }
      },
    ),
  );
}


}
