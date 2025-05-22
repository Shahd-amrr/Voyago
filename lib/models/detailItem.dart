import 'review.dart';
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
  final DateTime createdAt = DateTime.now();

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
      'mainImage': map['Reservable']?['MainImage'] ?? '',
      'name': map['Reservable']['EntityName'] ?? '',
      'price': (map['Reservable']['Price'] ?? 0.0).toDouble(),
      'description': map['Description'] ?? '',
      'provider':
          map['Provider']?['ProviderName'] ??
          (map['TourismCompany'] as List?)
              ?.map((company) => company['Name'] as String)
              .join(', ') ??
          '',
      'mobileNumber': map['MobileNumber'] ?? '',
      'days': map['Days'] ?? 0,
      'nights': map['Nights'] ?? 0,
      'status': map['Status'] ?? 'Active',
      'placesToVisit':
          (map['PlacesToVisit'] as List<dynamic>? ?? [])
              .map((e) => e as String)
              .toList(),
      'city':
          map['City']?['CityName'] ??
          map['Hotel']?['City']?['CityName'] ??
          map['Reservable']?['City']?['CityName'] ??
          '',
      'country':
          map['City']?['Country']?['CountryName'] ??
          map['Reservable']?['City']?['Country']?['CountryName'] ??
          '',
      'isAvailable': map['IsAvailable'] ?? true,
      'imagesUrl':
          (map['Reservable']?['Images'] as List<dynamic>? ?? [])
              .map((e) => e['ImageURL'] as String)
              .toList(),
      'reviews':
          (map['Reviews'] as List<dynamic>? ??
                  map['Reservable']?['Reviews'] as List<dynamic>? ??
                  [])
              .map((e) => Review.fromMap(e as Map<String, dynamic>))
              .toList(),
      'amenities':
          (map['Amenities'] as List<dynamic>? ?? [])
              .map((e) => e['AmenityName'] as String)
              .toList(),
      'starsNumber': map['Hotel']?['StarsNumber'] ?? 0,
      'bedrooms': map['Rentals']?['Bedrooms'] ?? 0,
      'sleeps': map['Rentals']?['Sleeps'] ?? 0,
      'bathrooms': map['Rentals']?['Bathrooms'] ?? 0,
      'securityDeposit': (map['Rentals']?['SecurityDeposit'] ?? 0.0).toDouble(),
      'destinationCity': map['DestinationCity']?['CityName'] ?? '',
      'destinationCountry':
          map['DestinationCity']?['Country']?['CountryName'] ?? '',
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
