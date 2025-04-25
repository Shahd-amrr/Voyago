import 'detailItem.dart';
import 'review.dart';

class Property extends DetailItem {
  final int bedrooms;
  final int sleeps;
  final int bathrooms;

  Property({
    required super.id,
    required String super.mainImageUrl,
    required String super.title,
    required double super.price,
    required String super.location,
    required double super.rating,
    super.description,
    super.provider,
    super.weather,
    bool super.isFavorite = false,
    super.imagesUrl,
    super.reviews,
    super.amenities,
    required this.bedrooms,
    required this.sleeps,
    required this.bathrooms,
  });

  factory Property.fromMap(Map<String, dynamic> map) {
    return DetailItem.fromMap(
      map,
      (map) => Property(
        id: map['id'] ?? '',
        mainImageUrl: map['mainImageUrl'] ?? '',
        title: map['title'] ?? '',
        price: (map['price'] ?? 0.0).toDouble(),
        location: map['location'] ?? '',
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
        bedrooms: map['bedrooms'] ?? 0,
        sleeps: map['sleeps'] ?? 0,
        bathrooms: map['bathrooms'] ?? 0,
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
    };
  }

  String get propertyDetails =>
      '$bedrooms bedrooms • Sleeps $sleeps • $bathrooms bathrooms';

  @override
  List<Review> get reviews => super.reviews;

  @override
  void addReview(Review review) {
    super.reviews;
    super.reviews.add(review);
  }
}
