import 'detailItem.dart';
import 'review.dart';

class Hotel extends DetailItem {
  final int starsNum;

  Hotel({
    required super.id,
    required super.mainImage,
    required super.name,
    required String locationLink,
    required super.price,
    super.rating,
    super.description,
    super.provider,
    super.weather,
    super.mobileNumber,
    super.isFavorite = false,
    super.imagesUrl,
    super.reviews,
    super.amenities,
    super.city,
    super.country,
    required this.starsNum,
    super.isAvailable,
  });

  factory Hotel.fromMap(Map<String, dynamic> map) {
    return DetailItem.fromMap(
      map,
      (map) => Hotel(
        id: map['id'] ?? '',
        mainImage: map['mainImage'] ?? '',
        name: map['name'] ?? '',
        locationLink: map['location'] ?? '',
        price: (map['price'] ?? 0.0).toDouble(),
        rating: (map['rating'] ?? 0.0).toDouble(),
        description: map['description'],
        provider: map['provider'],
        weather: map['weather'],
        mobileNumber: map['mobilNumber'],
        city: map['city'],
        country: map['country'],
        isFavorite: map['isFavorite'] ?? false,
        isAvailable: map['isAvailable'] ?? true,
        imagesUrl: List<String>.from(map['imagesUrl'] ?? []),
        reviews:
            (map['reviews'] as List?)
                ?.map((review) => Review.fromMap(review))
                .toList() ??
            [],
        amenities: List<String>.from(map['amenities'] ?? []),
        starsNum: map['starsNum'] ?? 0,
      ),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    final baseMap = super.toMap();
    return {...baseMap, 'name': name, 'starsNum': starsNum};
  }

  String get top => super.address;
}
