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
  final String destinationCity;
  final String destinationCountry;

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
    required this.destinationCity,
    required this.destinationCountry,
    super.name,
    super.description,
    super.mobileNumber,
    super.provider,
    super.weather,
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
      (m) => Package(
        id: m['id'] ?? '',
        mainImage: m['mainImage'] ?? '',
        price: (m['price'] ?? 0.0).toDouble(),
        city: m['city'] ?? '',
        country: m['country'] ?? '',
        days: m['days'] ?? 0,
        nights: m['nights'] ?? 0,
        name: m['name'] ?? '',
        description: m['description'] ?? '',
        provider: m['provider'] ?? '',
        weather: m['weather'] ?? '',
        mobileNumber: m['mobileNumber'] ?? '',
        isAvailable: m['isAvailable'] ?? true,
        imagesUrl: List<String>.from(m['imagesUrl'] ?? []),
        reviews: List<Review>.from(
          (m['reviews'] ?? []).map((review) => review as Review),
        ),
        amenities: List<String>.from(m['amenities'] ?? []),
        placesToVisit: List<String>.from(m['placesToVisit'] ?? []),
        hotelOptions: List<String>.from(m['hotelOptions'] ?? []),
        startDate:
            m['startDate'] is DateTime
                ? m['startDate']
                : DateTime.tryParse(m['startDate'] ?? '') ?? DateTime.now(),
        endDate:
            m['endDate'] is DateTime
                ? m['endDate']
                : DateTime.tryParse(m['endDate'] ?? '') ?? DateTime.now(),
        status: m['status'] ?? 'Active',
        destinationCity: m['destinationCity'] ?? '',
        destinationCountry: m['destinationCountry'] ?? '',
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

  String get destination => "$destinationCity, $destinationCountry";
}
