import 'detailItem.dart';
import 'review.dart';

class Package extends DetailItem {
  final int days;
  final int nights;
  final List<String> placestovisit;
  final List<String> hotelOptions;
  final String startDate;
  final String endDate;
  final String status;

  Package({
    required super.id,
    required super.mainImage, 
    required super.price,
    required super.city,
    required super.country,
    required this.days,
    required this.nights,
    required this.hotelOptions,
    required this.startDate,
    required this.endDate,
    super.name,
    super.description,
    super.mobilNumber,
    super.provider,
    super.rating,
    super.weather,
    super.isFavorite = false,
    super.isAvailable = true,
    super.imagesUrl,
    super.reviews,
    super.amenities,
    this.placestovisit = const [],
    this.status = "Active",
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
        name: map['name'],
        description: map['description'],
        provider: map['provider'],
        rating: (map['rating'] ?? 0.0).toDouble(),
        weather: map['weather'],
        mobilNumber: map['mobilNumber'],
        isFavorite: map['isFavorite'] ?? false,
        isAvailable: map['isAvailable'] ?? true,
        imagesUrl: List<String>.from(map['imagesUrl'] ?? []),
        reviews: List<Review>.from(
            (map['reviews'] ?? []).map((review) => Review.fromMap(review))),
        amenities: List<String>.from(map['amenities'] ?? []),
        placestovisit: List<String>.from(map['placestovisits'] ?? []),
        hotelOptions: List<String>.from(map['hotelOptions'] ?? []),
        startDate: map['startDate'] ?? '',
        endDate: map['endDate'] ?? '',
        status: map['status'] ?? 'Active',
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
      'placestovisits': placestovisit,
      'hotelOptions': hotelOptions,
      'startDate': startDate,
      'endDate': endDate,
      'status': status
    };
  }

  String get duration => '$days days/$nights nights';
  
  String get top => provider;
  
  String get middle => "$city, $country";
  
  String get buttom => duration;
}
