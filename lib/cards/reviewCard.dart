import 'package:flutter/material.dart';
import '../models/review.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../theme.dart';
import '../database/supabase_service.dart';
import '../models/user.dart';

class ReviewCard extends StatelessWidget {
  final Review review;
  final String userAvatar =
      "https://static.vecteezy.com/system/resources/previews/005/544/718/non_2x/profile-icon-design-free-vector.jpg";

  const ReviewCard({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final supabaseService = SupabaseService();
    print("ReviewCard: ${review.imagesUrl}");
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.Thistle,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Info
          FutureBuilder<TravelUser>(
            future: supabaseService.getUserData(review.userID),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      child: CircularProgressIndicator(),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 100,
                            height: 16,
                            child: LinearProgressIndicator(),
                          ),
                          SizedBox(height: 4),
                          SizedBox(
                            width: 60,
                            height: 12,
                            child: LinearProgressIndicator(),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      backgroundImage: NetworkImage(userAvatar),
                      radius: 20,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Unknown User",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            "Error loading user data",
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }

              final user = snapshot.data!;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundImage: NetworkImage(
                      user.profilePic.isNotEmpty ? user.profilePic : userAvatar,
                    ),
                    radius: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          timeago.format(review.date),
                          style: TextStyle(
                            color: AppColors.CodGray,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),

          // Comment Text
          Text(review.reviewText),

          // Images
          if (review.imagesUrl.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: review.imagesUrl.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, imageIndex) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      review.imagesUrl[imageIndex],
                      width: 150,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 150,
                          color: AppColors.Platinum,
                          child: const Icon(Icons.broken_image),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
