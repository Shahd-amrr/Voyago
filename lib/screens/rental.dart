import 'package:flutter/material.dart';
import '../models/RentalProperty.dart'; // Import your Property model
import 'package:url_launcher/url_launcher.dart';

class PropertyCard extends StatelessWidget {
  final Property property;

  const PropertyCard({Key? key, required this.property}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Property Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                property.imageUrl,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 120,
                    height: 120,
                    color: Colors.grey[300],
                    child: const Icon(
                      Icons.image_not_supported,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 16),
            // Property Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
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
                  // Amenities
                  Row(
                    children: [
                      const Icon(Icons.bed, size: 18, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('${property.bedrooms} Bedroom'),
                      const SizedBox(width: 12),
                      const Icon(Icons.people, size: 18, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('Sleeps ${property.sleeps}'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.shower, size: 18, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('${property.bathrooms} Bathroom'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Location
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
                        Icon(
                          Icons.location_on,
                          size: 18,
                          color: Colors.purple[400],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'View on Maps',
                          style: TextStyle(
                            color: Colors.purple[400],
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Rating and Price
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Star Rating
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            index < property.rating.floor()
                                ? Icons.star
                                : (index < property.rating
                                    ? Icons.star_half
                                    : Icons.star_border),
                            color: Colors.amber,
                            size: 20,
                          );
                        }),
                      ),
                      // Price
                      Text(
                        '${property.price.toStringAsFixed(2)}\$',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RentalScreen extends StatelessWidget {
  List<Property> properties = [
    Property(
      id: "1",
      title: "Private Room in apartment Luxury, Clean...",
      bedrooms: 1,
      sleeps: 2,
      bathrooms: 1,
      price: 300.00,
      imageUrl: "https://example.com/private-room.jpg", // Replace with real URL
      rating: 4.5, // Add a default rating
      location: "123 Luxury Street, City", // Add location for maps
    ),
    Property(
      id: "2",
      title: "Waterfront Penthouse Apt. with a Stunning Vi...",
      bedrooms: 4,
      sleeps: 10,
      bathrooms: 2,
      price: 500.13,
      imageUrl: "https://example.com/penthouse.jpg",
      rating: 4.8,
      location: "456 Ocean Avenue, City",
    ),
    // Add other properties similarly...
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        itemCount: properties.length,
        itemBuilder: (context, index) {
          return PropertyCard(property: properties[index]);
        },
      ),
    );
  }
}
