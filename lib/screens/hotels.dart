import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
            id: DummyData.dummyHotels[index].id,
            image: DummyData.dummyHotels[index].mainImageUrl,
            title: DummyData.dummyHotels[index].title,
            subTitle: DummyData.dummyHotels[index].address(),
            rating: DummyData.dummyHotels[index].rating,
            onTap: () {
              // Add tap handling if needed
              context.push('/details/${DummyData.dummyHotels[index].id}/Hotel');
            },
          );
        },
      ),
    );
  }
}
