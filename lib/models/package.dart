import 'detailItem.dart';
import 'review.dart';

class Package extends DetailItem {
  final String destination;
  final String country;
  final int days;
  final int nights;

  Package({
    required super.id,
    required String mainImageUrl,
    required double price,
    required this.destination,
    required this.country,
    required this.days,
    required this.nights,
    String? description,
    String? provider,
    double? rating,
    String? weather,
    bool isFavorite = false,
    List<String>? imagesUrl,
    List<Review>? reviews,
    List<String>? amenities,
    List<String>? inclusions,
    List<String>? itinerary,
  }) : super(
         mainImageUrl: mainImageUrl,
         title: destination,
         price: price,
         location: country,
         description: description,
         provider: provider,
         rating: rating,
         weather: weather,
         isFavorite: isFavorite,
         imagesUrl: imagesUrl,
         reviews: reviews,
         amenities: amenities,
         inclusions: inclusions,
         itinerary: itinerary,
       );

  factory Package.fromMap(Map<String, dynamic> map) {
    return DetailItem.fromMap(
      map,
      (map) => Package(
        id: map['id'] ?? '',
        mainImageUrl: map['mainImageUrl'] ?? '',
        price: (map['price'] ?? 0.0).toDouble(),
        destination: map['destination'] ?? '',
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
            (map['reviews'] as List?)
                ?.map((review) => Review.fromMap(review))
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
      'destination': destination,
      'country': country,
      'days': days,
      'nights': nights,
    };
  }

  String get fullDestination => '$destination, $country';
  String get duration => '$days days/$nights nights';
}
