import 'package:flutter/material.dart';
import '../models/hotel.dart';
import '../theme.dart';

class HotelCard extends StatelessWidget {
  final Hotel hotel;
  final Function()? onTap;

  const HotelCard({super.key, required this.hotel, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.SmokyWhite,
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
              // Hotel Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  hotel.mainImageUrl ?? '',
                  width: 120,
                  height: 120,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 120,
                      height: 120,
                      color: AppColors.Platinum,
                      child: const Icon(
                        Icons.image_not_supported,
                        color: AppColors.Fedora,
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
                      hotel.location!,
                      style: TextStyle(fontSize: 14, color: AppColors.Fedora),
                    ),
                    const SizedBox(height: 4),
                    // Hotel Name
                    Text(
                      hotel.title!,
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
                          index < hotel.rating!.floor()
                              ? Icons.star
                              : (index < (hotel.rating ?? 0.0)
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
