import 'review.dart';

abstract class DetailItem {
  final String id;
  String mainImage;
  String name;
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
    String this.mainImage = "",
    String this.name = "",
    String this.provider = "",
    double this.rating = 0.0,
    String this.weather = "",
    String this.location = "",
    bool this.isFavorite = false,
    double this.price = 0.0,
    String this.description = "",
    List<String> this.imagesUrl = const [],
    List<Review>this.reviews = const [],
    List<String> this.amenities = const [],
    List<String> this.inclusions = const [],
    List<String> this.itinerary = const [],
    String this.city = "",
    String this.country = "",
    String this.feature = "",
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mainImage': mainImage,
    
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
    
  String get title => name;
}
