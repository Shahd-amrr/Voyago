import 'package:flutter/material.dart';

Icon chooseIcon(String iconType, dynamic value, {int index = 0}) {
  switch (iconType) {
    case 'bed':
      return Icon(
        value >= 3 ? Icons.king_bed : Icons.bed,
        size: 18,
        color: Colors.grey,
      );
    case 'people':
      return Icon(
        value >= 5 ? Icons.groups : Icons.person,
        size: 18,
        color: Colors.grey,
      );
    case 'bathroom':
      return Icon(
        value >= 2 ? Icons.bathtub : Icons.shower,
        size: 18,
        color: Colors.grey,
      );
    case 'location':
      return Icon(Icons.location_on, size: 18, color: Colors.purple[400]);
    case 'star':
      // Determine the star icon based on the rating
      if (index < value.floor()) {
        return Icon(Icons.star, color: Colors.amber, size: 20);
      } else if (index < value && index + 1 > value) {
        return Icon(Icons.star_half, color: Colors.amber, size: 20);
      } else {
        return Icon(Icons.star_border, color: Colors.amber, size: 20);
      }

    default:
      return Icon(Icons.help_outline, size: 18, color: Colors.grey);
  }
}

// Utility function to get IconData from amenity icon name string
IconData getAmenityIconData(String iconName) {
  switch (iconName.toLowerCase()) {
    case 'local_parking':
      return Icons.local_parking;
    case 'fitness_center':
      return Icons.fitness_center;
    case 'free_breakfast':
      return Icons.free_breakfast;
    case 'pets':
      return Icons.pets;
    case 'pets_rounded':
      return Icons.pets_rounded;
    case 'wifi':
      return Icons.wifi;
    case 'local_taxi':
      return Icons.local_taxi;
    case 'bike_scooter':
      return Icons.bike_scooter;
    case 'sports_gymnastics':
      return Icons.sports_gymnastics;
    case 'spa':
      return Icons.spa;
    case 'pool':
      return Icons.pool;
    case 'sauna':
      return Icons.hot_tub;
    default:
      return Icons.help_outline; // Default icon if not found
  }
}
