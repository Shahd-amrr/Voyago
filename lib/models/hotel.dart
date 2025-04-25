import 'detailItem.dart';
import 'review.dart';

class Hotel extends DetailItem {
  Hotel({
    required super.id,
    required String super.mainImageUrl,
    required String name,
    required String super.location,
    required double super.price,
    required double super.rating,
    super.description,
    super.provider,
    super.weather,
    bool super.isFavorite = false,
    super.imagesUrl,
    super.reviews,
    super.amenities,
  }) : super(title: name);

  factory Hotel.fromMap(Map<String, dynamic> map) {
    return DetailItem.fromMap(
      map,
      (map) => Hotel(
        id: map['id'] ?? '',
        mainImageUrl: map['mainImageUrl'] ?? '',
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
