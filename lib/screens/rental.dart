import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
// Your theme colors herff

class RentalScreen extends StatelessWidget {
  final List<Map<String, dynamic>> rentalProperties = [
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
      appBar: AppBar(title: Text('Home')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Where are you going?',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Hot Deals • Packages • Hotels • Rentals • Transportations',
            style: TextStyle(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          Expanded(
            child: ListView.builder(
              itemCount: rentalProperties.length,
              itemBuilder: (context, index) {
                final property = rentalProperties[index];
                return Card(
                  margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: ListTile(
                    title: Text(property['title']),
                    subtitle: Text('${property['details']}\nPrice: ${property['price']}'),
                    trailing: Icon(Icons.star, color: Colors.amber),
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
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.wb_sunny), label: 'Weather'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Saved'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          // Handle bottom navigation
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          // Handle add rent action
        },
      ),
    );
  }
}