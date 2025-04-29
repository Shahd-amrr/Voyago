import 'detailItem.dart';
import 'review.dart';

class Hotel extends DetailItem {
  Hotel({
    required super.id,
    required super.mainImage,
    required super.name,
    required super.location,
    required super.price,
    required super.rating,
    super.description,
    super.provider,
    super.weather,
    super.isFavorite = false,
    super.imagesUrl,
    super.reviews,
    super.amenities,
  });

  factory Hotel.fromMap(Map<String, dynamic> map) {
    return DetailItem.fromMap(
      map,
      (map) => Hotel(
        id: map['id'] ?? '',
        mainImage: map['mainImage'] ?? '',
        name: map['name'] ?? '',
        location: map['location'] ?? '',
        price: (map['price'] ?? 0.0).toDouble(),
        rating: (map['rating'] ?? 0.0).toDouble(),
        description: map['description'],
        provider: map['provider'],
        weather: map['weather'],
        isFavorite: map['isFavorite'] ?? false,
        imagesUrl: List<String>.from(map['imagesUrl'] ?? []),
        reviews:
            (map['reviews'] as List)
                .map((review) => Review.fromMap(review))
                .toList(),
        amenities: List<String>.from(map['amenities'] ?? []),
      ),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    final baseMap = super.toMap();
    return {
      ...baseMap,
      'name': title, // name is stored as title in base class
    };
  }
}
