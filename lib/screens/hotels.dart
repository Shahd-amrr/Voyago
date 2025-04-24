import 'package:flutter/material.dart';
import '../models/hotel.dart';
import '../cards/hotelCard.dart';

List<Hotel> dummyHotels = [
  Hotel(
    id: "h1",
    name: "The London West Hollywood at Beverly",
    location: "West Hollywood, California",
    mainImageUrl:
        "https://dynamic-media-cdn.tripadvisor.com/media/photo-o/0e/17/94/ce/the-london-west-hollywood.jpg?w=900&h=-1&s=1",
    rating: 4.7,
    price: 299.99,
    amenities: ["Pool", "Spa", "Restaurant", "Free WiFi"],
    description: "Luxury 5-star hotel with rooftop views",
  ),
  Hotel(
    id: "h2",
    name: "Travelodge London City",
    location: "London, England",
    mainImageUrl:
        "https://dynamic-media-cdn.tripadvisor.com/media/photo-o/2d/17/bb/85/exterior.jpg?w=900&h=500&s=1",
    rating: 4.2,
    price: 149.50,
    amenities: ["Breakfast", "24/7 Front Desk", "Pet Friendly"],
    description: "Budget-friendly accommodation in central London",
  ),
  Hotel(
    id: "h3",
    name: "Crowne plaza istanbule-Florya,An lhg Hotel",
    location: "Istanbule,Turkiye",
    mainImageUrl:
        "https://imgcy.trivago.com/c_fill,d_dummy.jpeg,e_sharpen:60,f_auto,h_534,q_40,w_800/partner-images/ae/f6/328fb134eb0b6d1f5cdab0988c1fb4b97af9cb25e9a6dffbcb642a8f9da6.jpeg",
    rating: 4.2,
    price: 166.6,
    amenities: ["Breakfast", "24/7 Front Desk", "Pet Friendly"],
    description: "Budget-friendly accommodation in central London",
  ),
  Hotel(
    id: "h4",
    name: "Grand Hotel Seeschlösschen Sea Retreat & SPA",
    location: "Schleswig-Holstein, Germany",
    mainImageUrl: "https://example.com/travelodge.jpg",
    rating: 4.2,
    price: 166.6,
    amenities: ["Breakfast", "24/7 Front Desk", "Pet Friendly"],
    description: "Budget-friendly accommodation in central London",
  ),

  Hotel(
    id: "h5",
    name: "Hotel Clover Asoke",
    location: "Bangkok 10110, Thailand",
    mainImageUrl: "https://example.com/travelodge.jpg",
    rating: 5,
    price: 1800,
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
