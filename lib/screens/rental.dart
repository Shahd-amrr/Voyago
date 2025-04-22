import 'package:flutter/material.dart';

class RentalScreen extends StatelessWidget {
  const RentalScreen({Key? key}) : super(key: key);

  final List<Map<String, dynamic>> rentalProperties = const [
    {
      "title": "Private Room in Apartment Luxury, Clea...",
      "details": "1 Bedroom • Sleeps 2 • 1 Bathroom",
      "price": "300.00\$",
      "rating": 5.0,
    },
    {
      "title": "Waterfront Penthouse Apt. Stunning Vi...",
      "details": "4 Bedrooms • Sleeps 10 • 2 Bathrooms",
      "price": "500.13\$",
      "rating": 5.0,
    },
    {
      "title": "Stunning! 5-4 BR-Oceanfront-Apartment...",
      "details": "4 Bedrooms • Sleeps 8 • 5 Bathrooms",
      "price": "600.00\$",
      "rating": 5.0,
    },
    {
      "title": "Unique & Spacious Studio in Sil...",
      "details": "1 Bedroom • Sleeps 2 • 1 Bathroom",
      "price": "80.00\$",
      "rating": 4.5,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rental')),
      body: Column(
        children: [
          // Use Expanded to give the ListView proper constraints
          Expanded(
            child: ListView.builder(
              itemCount: rentalProperties.length,
              itemBuilder: (context, index) {
                final property = rentalProperties[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: ListTile(
                    title: Text(
                      property['title'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${property['details']}\nPrice: ${property['price']}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.star, color: Colors.amber),
                    onTap: () {
                      // Add action to navigate or view details
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          // Handle add rent action
        },
      ),
    );
  }
}