import '../models/amenity.dart';

import 'review.dart';
import '../database/supabase_service.dart';
import 'city.dart';
import 'country.dart';

abstract class DetailItem {
  final String id;
  String mainImage;
  String name;
  String provider;
  String weather;
  String mobileNumber;
  double price;
  String description;
  City? city;
  Country? country;
  List<String> imagesUrl;
  List<Review> reviews;
  List<Amenity> amenities;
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
    this.city,
    this.country,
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
      // Convert Review objects to maps
      'Reviews': reviews.map((review) => review.toMap()).toList(),
      // Convert Amenity objects to maps
      'Amenities': amenities.map((amenity) => amenity.toMap()).toList(),
      // Convert City and Country objects to maps
      'City': city?.toMap(),
      'Country': country?.toMap(),
      'MobileNumber': mobileNumber,
      'IsAvailable': isAvailable,
      'CreatedAt': createdAt.toIso8601String(),
    };
  }

  static T fromMap<T extends DetailItem>(
    Map<String, dynamic> map,
    T Function(Map<String, dynamic>) creator,
  ) {
    final item = creator({
      'id':
          map['EntityID'] ??
          map['Hotel']?['EntityID'] ??
          map['Reservable']?['EntityID'] ??
          '',
      'mainImage': map['MainImage'] ?? map['Reservable']?['MainImage'] ?? '',
      'name':
          map['EntityName'] ??
          map['Reservable']?['EntityName'] ??
          map['Hotel']?['Facility']?['Reservable']?['EntityName'] ??
          '',
      'price': (map['Price'] ?? map['Reservable']?['Price'] ?? 0.0).toDouble(),
      'description': map['Description'] ?? '',
      'provider':
          map['Provider']?['ProviderName'] ??
          (map['TourismCompany'] as List? ??
                  map['Reservable']?['Package']?['TourismCompany'] as List?)
              ?.map((company) => company['Name'] as String)
              .join(', ') ??
          '',
      'mobileNumber': map['MobileNumber'] ?? '',
      'days': map['Days'] ?? map['Reservable']?['Package']?['Days'] ?? 0,
      'nights': map['Nights'] ?? map['Reservable']?['Package']?['Nights'] ?? 0,
      'status':
          map['Status'] ?? map['Reservable']?['Package']?['Status'] ?? 'Active',
      'placesToVisit':
          (map['PlacesToVisit'] as List<dynamic>? ?? [])
              .map((e) => e as String)
              .toList(),
      'city':
          map['City'] != null
              ? City.fromMap(map['City'])
              : map['Hotel']?['City'] != null
              ? City.fromMap(map['Hotel']?['City'])
              : map['Reservable']?['City'] != null
              ? City.fromMap(map['Reservable']?['City'])
              : City.fromMap({}),
      'country':
          map['City']?['Country'] != null
              ? Country.fromMap(map['City']?['Country'])
              : map['Reservable']?['City']?['Country'] != null
              ? Country.fromMap(map['Reservable']?['City']?['Country'])
              : Country.fromMap({}),
      'isAvailable': map['IsAvailable'] ?? true,
      'imagesUrl':
          (map['Reservable']?['Images'] as List<dynamic>? ?? [])
              .map((e) => e['ImageURL'] as String? ?? '')
              .where((url) => url.isNotEmpty)
              .toList(),
      'reviews':
          (map['Reviews'] as List<dynamic>? ??
                  map['Reservable']?['Reviews'] as List<dynamic>? ??
                  [])
              .where((e) => e != null)
              .map(
                (e) =>
                    e is Review ? e : Review.fromMap(e as Map<String, dynamic>),
              )
              .toList(),
      'amenities':
          (map['Amenities'] as List<dynamic>? ?? [])
              .map((e) => Amenity.fromMap(e))
              .toList(),
      'starsNumber': map['Hotel']?['StarsNumber'] ?? 0,
      'bedrooms':
          map['Rentals']?['Bedrooms'] ??
          map['Reservable']?['Facility']?['Rentals']?['Bedrooms'] ??
          0,
      'sleeps':
          map['Rentals']?['Sleeps'] ??
          map['Reservable']?['Facility']?['Rentals']?['Sleeps'] ??
          0,
      'bathrooms':
          map['Rentals']?['Bathrooms'] ??
          map['Reservable']?['Facility']?['Rentals']?['Bathrooms'] ??
          0,
      'securityDeposit':
          (map['Rentals']?['SecurityDeposit'] ??
                  map['Reservable']?['Facility']?['Rentals']?['SecurityDeposit'] ??
                  0.0)
              .toDouble(),
      'destinationCities':
          (map['DestinationCities'] as List? ?? [])
              .map((city) => City.fromMap(city))
              .toList(),
      'destinationCountries':
          (map['DestinationCities'] as List? ?? [])
              .map(
                (city) =>
                    city['Country'] != null
                        ? Country.fromMap(city['Country'])
                        : Country.fromMap({}),
              )
              .toList(),
      'locationLink':
          map['LocationLink'] ??
          map['Reservable']?['Facility']?['LocationLink'] ??
          '',
      'weather':
          map['Weather'] ?? map['Reservable']?['Facility']?['Weather'] ?? '',
    });
    return item;
  }

  void addReview(Review review) {
    reviews.add(review);
    SupabaseService().addReview(review);
  }

  String get address => "${city!.cityName}, ${country!.countryName}";

  double get rating {
    if (reviews.isEmpty) return 0.0;
    final total = reviews.fold<double>(0.0, (sum, r) => sum + r.rating);
    return total / reviews.length;
  }

  void updateAvailability(bool available) {
    isAvailable = available;
  }
}
