import 'detailItem.dart';
import 'review.dart';

class Property extends DetailItem {
  final int bedrooms;
  final int sleeps;
  final int bathrooms;

  Property({
    required super.id,
    required String mainImageUrl,
    required String title,
    required double price,
    required String location,
    required double rating,
    String? description,
    String? provider,
    String? weather,
    bool isFavorite = false,
    List<String>? imagesUrl,
    List<Review>? reviews,
    List<String>? amenities,
    required this.bedrooms,
    required this.sleeps,
    required this.bathrooms,
  }) : super(
         mainImageUrl: mainImageUrl,
         title: title,
         price: price,
         location: location,
         rating: rating,
         description: description,
         provider: provider,
         weather: weather,
         isFavorite: isFavorite,
         imagesUrl: imagesUrl,
         reviews: reviews,
         amenities: amenities,
       );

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
            (map['reviews'] as List?)
                ?.map((review) => Review.fromMap(review))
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

  List<Review> get reviews => super.reviews ?? [];

  void addReview(Review review) {
    super.reviews ??= [];
    super.reviews!.add(review);
  }
}
