import 'detailItem.dart';
import 'review.dart';

class Property extends DetailItem {
  final int bedrooms;
  final int sleeps;
  final int bathrooms;
  final String locationLink;
  final double securityDeposit;

  Property({
    required super.id,
    required super.mainImage,
    required super.name,
    required super.price,
    required super.city,
    required super.country,
    required this.locationLink,
    required this.bedrooms,
    required this.sleeps,
    required this.bathrooms,
    required this.securityDeposit,
    super.rating,
    super.description,
    super.provider,
    super.weather,
    super.mobileNumber,
    super.isFavorite = false,
    super.isAvailable = true,
    super.imagesUrl,
    super.reviews,
    super.amenities,
  });

  factory Property.fromMap(Map<String, dynamic> map) {
    return DetailItem.fromMap(
      map,
      (map) => Property(
        id: map['id'] ?? '',
        mainImage: map['mainImage'] ?? '',
        name: map['name'] ?? '',
        price: (map['price'] ?? 0.0).toDouble(),
        locationLink: map['locationLink'] ?? '',
        rating: (map['rating'] ?? 0.0).toDouble(),
        description: map['description'],
        provider: map['provider'],
        weather: map['weather'],
        mobileNumber: map['mobileNumber'],
        isFavorite: map['isFavorite'] ?? false,
        isAvailable: map['isAvailable'] ?? true,
        imagesUrl: List<String>.from(map['imagesUrl'] ?? []),
        reviews: List<Review>.from(
          (map['reviews'] ?? []).map((review) => Review.fromMap(review)),
        ),
        amenities: List<String>.from(map['amenities'] ?? []),
        bedrooms: map['bedrooms'] ?? 0,
        sleeps: map['sleeps'] ?? 0,
        bathrooms: map['bathrooms'] ?? 0,
        city: map['city'] ?? '',
        country: map['country'] ?? '',
        securityDeposit: (map['securityDeposit'] ?? 0.0).toDouble(),
      ),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    final baseMap = super.toMap();
    return {
      ...baseMap,
      'bedrooms': bedrooms,
      'sleeps': sleeps,
      'bathrooms': bathrooms,
      'securityDeposit': securityDeposit,
    };
  }

  String get propertyDetails =>
      '$bedrooms bedrooms • Sleeps $sleeps • $bathrooms bathrooms';
}
