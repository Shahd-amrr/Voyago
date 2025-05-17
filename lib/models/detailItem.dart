import 'review.dart';
import 'package:intl/intl.dart';
import '../database/supabase_service.dart';

abstract class DetailItem {
  final String id;
  String mainImage;
  String name;
  String provider;
  String weather;
  String mobileNumber;
  double price;
  String description;
  String city;
  String country;
  List<String> imagesUrl;
  List<Review> reviews;
  List<String> amenities;
  bool isAvailable = true;
  final String createdAt = DateFormat('dd/MM/yyyy').format(DateTime.now());

  DetailItem({
    required this.id,
    this.mainImage = "",
    this.name = "",
    this.provider = "",
    this.weather = "",
    this.price = 0.0,
    this.description = "",
    this.imagesUrl = const [],
    this.reviews = const [],
    this.amenities = const [],
    this.city = "",
    this.country = "",
    this.mobileNumber = "",
    this.isAvailable = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'EntityID': id,
      'MainImage': mainImage,
      'EntityName': name,
      'Provider': provider,
      'Weather': weather,
      'Price': price,
      'Description': description,
      'ImagesURL': imagesUrl,
      'Reviews': reviews.map((review) => review.toMap()).toList(),
      'menities': amenities,
      'City': city,
      'Country': country,
      'MobileNumber': mobileNumber,
      'IsAvailable': isAvailable,
      'CreatedAt': createdAt,
    };
  }

  static T fromMap<T extends DetailItem>(
    Map<String, dynamic> map,
    T Function(Map<String, dynamic>) creator,
  ) {
    final item = creator({
      'id': map['EntityID'] ?? '',
      'mainImage': map['MainImage'] ?? '',
      'name': map['EntityName'] ?? '',
      'price': (map['Price'] ?? 0.0).toDouble(),
      'description': map['Description'] ?? '',
      'provider': map['Provider'] ?? '',
      'weather': map['Weather'] ?? '',
      'mobileNumber': map['MobileNumber'] ?? '',
      'city': map['City']?['CityName'] ?? '',
      'country': map['City']?['Country']?['CountryName'] ?? '',
      'isAvailable': map['IsAvailable'] ?? true,
      'imagesUrl':
          (map['Images'] as List<dynamic>? ?? [])
              .map((e) => e['ImageURL'] as String)
              .toList(),
      'reviews':
          (map['Reviews'] as List<dynamic>? ?? [])
              .map((e) => Review.fromMap(e as Map<String, dynamic>))
              .toList(),
      'amenities':
          (map['Amenities'] as List<dynamic>? ?? [])
              .map((e) => e as String)
              .toList(),
    });
    return item;
  }

  void addReview(Review review) {
    reviews.add(review);
    SupabaseService().addReview(review);
  }

  String get address => "$city, $country";

  double get rating {
    if (reviews.isEmpty) return 0.0;
    final total = reviews.fold<double>(0.0, (sum, r) => sum + r.rating);
    return total / reviews.length;
  }

  void updateAvailability(bool available) {
    isAvailable = available;
  }
}
