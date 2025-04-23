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
