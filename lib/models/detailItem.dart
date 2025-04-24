import 'review.dart';

abstract class DetailItem {
  final String id;
  String? mainImageUrl;
  String? title;
  String? provider;
  double? rating;
  String? weather;
  String? location;
  bool? isFavorite = false;
  double? price;
  String? description;
  List<String>? imagesUrl;
  List<Review>? reviews;
  List<String>? amenities;
  List<String>? inclusions;
  List<String>? itinerary;

  DetailItem({
    required this.id,
    this.mainImageUrl,
    this.title,
    this.provider,
    this.rating,
    this.weather,
    this.location,
    this.isFavorite,
    this.price,
    this.description,
    this.imagesUrl,
    this.reviews,
    this.amenities,
    this.inclusions,
    this.itinerary,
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
      'reviews': reviews?.map((review) => review.toMap()).toList(),
      'amenities': amenities,
      'inclusions': inclusions,
      'itinerary': itinerary,
    };
  }

  static T fromMap<T extends DetailItem>(
    Map<String, dynamic> map,
    T Function(Map<String, dynamic>) creator,
  ) {
    return creator(map);
  }

  void addReview(Review review) {
    reviews ??= [];
    reviews!.add(review);
  }
}
