import 'detailItem.dart';
import 'review.dart';
import 'package:intl/intl.dart';

class Package extends DetailItem {
  final int days;
  final int nights;
  final List<String> placesToVisit;
  final List<String> hotelOptions;
  final DateTime startDate;
  final DateTime endDate;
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
    super.mobileNumber,
    super.provider,
    super.rating,
    super.weather,
    super.isFavorite = false,
    super.isAvailable = true,
    super.imagesUrl,
    super.reviews,
    super.amenities,
    this.placesToVisit = const [],
    this.status = "Active",
  });

  factory Package.fromMap(Map<String, dynamic> map) {
    return DetailItem.fromMap(
      map,
      (map) => Package(
        id: map['id'] ?? '',
        mainImage: map['mainImage'] ?? '',
        price: (map['price'] ?? 0.0).toDouble(),
        city: map['city'] ?? '',
        country: map['country'] ?? '',
        days: map['days'] ?? 0,
        nights: map['nights'] ?? 0,
        name: map['packageName'],
        description: map['description'],
        provider: map['provider'],
        rating: (map['rating'] ?? 0.0).toDouble(),
        weather: map['weather'],
        mobileNumber: map['mobileNumber'],
        isFavorite: map['isFavorite'] ?? false,
        isAvailable: map['isAvailable'] ?? true,
        imagesUrl: List<String>.from(map['imagesUrl'] ?? []),
        reviews: List<Review>.from(
          (map['reviews'] ?? []).map((review) => Review.fromMap(review)),
        ),
        amenities: List<String>.from(map['amenities'] ?? []),
        placesToVisit: List<String>.from(map['placesToVisit'] ?? []),
        hotelOptions: List<String>.from(map['hotelOptions'] ?? []),
        startDate: DateTime.parse(
          map['startDate'] ?? DateFormat('dd/MM/yyyy').format(DateTime.now()),
        ),
        endDate: DateTime.parse(
          map['endDate'] ?? DateFormat('dd/MM/yyyy').format(DateTime.now()),
        ),
        status: map['status'] ?? 'Active',
      ),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    final baseMap = super.toMap();
    return {
      ...baseMap,
      'packageName': name,
      'days': days,
      'nights': nights,
      'placesToVisit': placesToVisit,
      'hotelOptions': hotelOptions,
      'startDate': DateFormat('dd/MM/yyyy').format(startDate),
      'endDate': DateFormat('dd/MM/yyyy').format(endDate),
      'status': status,
    };
  }

  String get duration => '$days days/$nights nights';

  String get top => provider;

  String get middle => "$country";

  String get buttom => duration;
}
