import 'package:flutter/widgets.dart';

import 'detailItem.dart';
import 'review.dart';

class Package extends DetailItem {
  final int days;
  final int nights;

  Package({
    required super.id,
    required String super.mainImage,
    required double super.price,
    required String super.city,
    required String super.country,
    required this.days,
    required this.nights,
    super.feature,
    super.name,
    super.description,
    super.provider,
    super.rating,
    super.weather,
    bool super.isFavorite = false,
    super.imagesUrl,
    super.reviews,
    super.amenities,
    super.inclusions,
    super.itinerary,
  });

  factory Package.fromMap(Map<String, dynamic> map) {
    return DetailItem.fromMap(
      map,
      (map) => Package(
        id: map['id'] ?? '',
        mainImage: map['mainImageUrl'] ?? '',
        price: (map['price'] ?? 0.0).toDouble(),
        city: map['destination'] ?? '',
        country: map['country'] ?? '',
        days: map['days'] ?? 0,
        nights: map['nights'] ?? 0,
        description: map['description'],
        provider: map['provider'],
        rating: (map['rating'] ?? 0.0).toDouble(),
        weather: map['weather'],
        isFavorite: map['isFavorite'] ?? false,
        imagesUrl: List<String>.from(map['imagesUrl'] ?? []),
        reviews:
            (map['reviews'] as List)
                .map((review) => Review.fromMap(review))
                .toList(),
        amenities: List<String>.from(map['amenities'] ?? []),
        inclusions: List<String>.from(map['inclusions'] ?? []),
        itinerary: List<String>.from(map['itinerary'] ?? []),
      ),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    final baseMap = super.toMap();
    return {
      ...baseMap,
      'destination': city,
      'country': country,
      'days': days,
      'nights': nights,
    };
  }

  String get duration => '$days days/$nights nights';

  @override
  String get title => '$city, $country';
}
