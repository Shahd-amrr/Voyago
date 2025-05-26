import '../models/amenity.dart';

import 'detailItem.dart';
import 'review.dart';

class Hotel extends DetailItem {
  final int starsNumber;
  final String locationLink;

  Hotel({
    required super.id,
    required super.mainImage,
    required super.name,
    required super.price,
    required this.locationLink,
    super.description,
    super.provider,
    super.weather,
    super.mobileNumber,
    super.imagesUrl,
    super.reviews,
    super.amenities,
    super.city,
    super.country,
    required this.starsNumber,
    super.isAvailable,
  });

  // Public factory using the generic DetailItem.fromMap
  factory Hotel.fromMap(Map<String, dynamic> map) {
    return DetailItem.fromMap(
      map,
      (m) => Hotel(
        id: m['id'] ?? '',
        mainImage: m['mainImage'] ?? '',
        name: m['name'] ?? '',
        locationLink: m['locationLink'] ?? '',
        price: (m['price'] ?? 0.0).toDouble(),
        description: m['description'] ?? '',
        provider: m['provider'] ?? '',
        weather: m['weather'] ?? '',
        mobileNumber: m['mobileNumber'] ?? '',
        city: m['city'] ?? '',
        country: m['country'] ?? '',
        isAvailable: m['isAvailable'] ?? true,
        imagesUrl: List<String>.from(m['imagesUrl'] ?? []),
        reviews: List<Review>.from(
          (m['reviews'] ?? []).map((review) => review as Review),
        ),
        amenities: List<Amenity>.from(m['amenities'] ?? []),
        starsNumber: m['starsNumber'] ?? 0,
      ),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    final baseMap = super.toMap();
    return {...baseMap, 'EntityName': name, 'StarsNum': starsNumber};
  }

  String get top => super.address;
}
