import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../cards/hotelCard.dart';
import '../database/supabase_service.dart';

class HotelsScreen extends StatefulWidget {
  const HotelsScreen({super.key});

  @override
  State<HotelsScreen> createState() => _HotelsScreenState();
}

class _HotelsScreenState extends State<HotelsScreen> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: SupabaseService().getHotels(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        // Check if the snapshot has data and if it's empty
        // If the data is empty, show a message
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No Hotels found at the moment'));
        }

        if (snapshot.hasData) {
          final hotels = snapshot.data!;

          return Scaffold(
            body: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: hotels.length,
              itemBuilder: (context, index) {
                return HotelCard(
                  id: hotels[index].id,
                  image: hotels[index].mainImage,
                  title: hotels[index].name,
                  subTitle: hotels[index].address,
                  rating: hotels[index].rating,
                  onTap: () {
                    context.push('/details/${hotels[index].id}/Hotel');
                  },
                );
              },
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Loading hotels...'),
              ],
            ),
          );
        }

        return const Center(child: Text('No Hotels found at the moment'));
      },
    );
  }
}
