import 'package:flutter/material.dart';
import '../cards/hotelCard.dart';
import '../database/dummyData.dart';

class HotelsScreen extends StatelessWidget {
  const HotelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: DummyData.dummyHotels.length,
        itemBuilder: (context, index) {
          return HotelCard(
            hotel: DummyData.dummyHotels[index],
            onTap: () {
              // Add tap handling if needed
            },
          );
        },
      ),
    );
  }
}
