import 'review.dart';

abstract class DetailItem {
  final String id;
  String mainImageUrl;
  String title;
  String provider;
  double rating;
  String weather;
  String location;
  bool isFavorite = false;
  double price;
  String description;
  String city;
  String country;
  String feature;
  List<String> imagesUrl;
  List<Review> reviews;
  List<String> amenities;
  List<String> inclusions;
  List<String> itinerary;

  DetailItem({
    required this.id,
    this.mainImageUrl = "",
    this.title = "",
    this.provider = "",
    this.rating = 0.0,
    this.weather = "",
    this.location = "",
    this.isFavorite = false,
    this.price = 0.0,
    this.description = "",
    this.imagesUrl = const [],
    this.reviews = const [],
    this.amenities = const [],
    this.inclusions = const [],
    this.itinerary = const [],
    this.city = "",
    this.country = "",
    this.feature = "",
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mainImageUrl': mainImageUrl,
      'title': title,
      'provider': provider,
      'rating': rating,
      'weather': weather,
      'location': location,
      'isFavorite': isFavorite,
      'price': price,
      'description': description,
      'imagesUrl': imagesUrl,
      'reviews': reviews.map((review) => review.toMap()).toList(),
      'amenities': amenities,
      'inclusions': inclusions,
      'itinerary': itinerary,
      'city': city,
      'country': country,
      'feature': feature,
    };
  }

  static T fromMap<T extends DetailItem>(
    Map<String, dynamic> map,
    T Function(Map<String, dynamic>) creator,
  ) {
    return creator(map);
  }

  void addReview(Review review) {
    reviews;
    reviews.add(review);
  }

  String subTitle() {
    return "${address()}\n$feature";
  }

  String address() {
    return "$city, $country";
  }
}
