import 'review.dart';
import 'package:intl/intl.dart';

abstract class DetailItem {
  final String id;
  String mainImage;
  String name;
  String provider;
  double rating;
  String weather;
  String mobileNumber;
  bool isFavorite = false;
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
    this.rating = 0.0, // hytshal m3 database
    this.weather = "",
    this.isFavorite = false,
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
      'id': id,
      'mainImage': mainImage,
      'name': name,
      'provider': provider,
      'rating': rating,
      'weather': weather,
      'isFavorite': isFavorite,
      'price': price,
      'description': description,
      'imagesUrl': imagesUrl,
      'reviews': reviews.map((review) => review.toMap()).toList(),
      'amenities': amenities,
      'city': city,
      'country': country,
      'mobileNumber': mobileNumber,
      'isAvailable': isAvailable,
      'createdAt': createdAt,
    };
  }

  static T fromMap<T extends DetailItem>(
    Map<String, dynamic> map,
    T Function(Map<String, dynamic>) creator,
  ) {
    map['reviews'] =
        (map['reviews'] as List)
            .map(
              (reviewMap) => Review.fromMap(reviewMap as Map<String, dynamic>),
            )
            .toList();
    map['createdAt'] = DateTime.parse(map['createdAt'] as String);
    return creator(map);
  }

  void addReview(Review review) {
    reviews.add(review);
  }

  String get address => "$city, $country";

  double get averageRating {
    if (reviews.isEmpty) return 0.0;
    double sum = reviews.fold(0.0, (prev, review) => prev + review.rating);
    return sum / reviews.length;
  }

  void toggleFavorite() {
    isFavorite = !isFavorite;
  }

  void updateAvailability(bool available) {
    isAvailable = available;
  }
}
