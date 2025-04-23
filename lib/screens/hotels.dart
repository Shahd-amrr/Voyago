import 'package:flutter/material.dart';
import '../models/hotel.dart';

class HotelCard extends StatelessWidget {
  final Hotel hotel;
  final Function()? onTap;

  const HotelCard({Key? key, required this.hotel, this.onTap})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
              // Hotel Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  hotel.imageUrl,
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
              // Hotel Details
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Location
                    Text(
                      hotel.location,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    // Hotel Name
                    Text(
                      hotel.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Rating
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          index < hotel.rating.floor()
                              ? Icons.star
                              : (index < hotel.rating
                                  ? Icons.star_half
                                  : Icons.star_border),
                          color: Colors.amber,
                          size: 20,
                        );
                      }),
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

List<Hotel> dummyHotels = [
  Hotel(
    id: "h1",
    name: "The London West Hollywood at Beverly",
    location: "West Hollywood, California",
    imageUrl: "https://example.com/london-west.jpg",
    rating: 4.7,
    price: 299.99,
    amenities: ["Pool", "Spa", "Restaurant", "Free WiFi"],
    description: "Luxury 5-star hotel with rooftop views",
  ),
  Hotel(
    id: "h2",
    name: "Travelodge London City",
    location: "London, England",
    imageUrl: "https://example.com/travelodge.jpg",
    rating: 4.2,
    price: 149.50,
    amenities: ["Breakfast", "24/7 Front Desk", "Pet Friendly"],
    description: "Budget-friendly accommodation in central London",
  ),
  // Add other hotels...
];

class HotelsScreen extends StatelessWidget {
  const HotelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: dummyHotels.length,
        itemBuilder: (context, index) {
          return HotelCard(
            hotel: dummyHotels[index],
            onTap: () {
              // Add tap handling if needed
            },
          );
        },
      ),
    );
  }
}
