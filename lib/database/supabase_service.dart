import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voyago/models/amenity.dart';
import '../models/user.dart';
import '../models/detailItem.dart';
import '../models/hotel.dart';
import '../models/package.dart';
import '../models/rentalProperty.dart';
import '../models/review.dart';
import '../models/currency.dart';
import '../models/country.dart';
import '../models/city.dart';
import '../models/notificationsPreferences.dart';
import '../models/notificationType.dart';
import '../functions/notificationHelper.dart';
import 'dart:io';
import 'package:path/path.dart' as path;

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // Add public getter for the client
  SupabaseClient get client => _client;

  getHotelsQuery() {
    return _client
        .from('Facility')
        .select('''
          *, 
          Provider(ProviderName),
          Hotel!inner(*), 
          Reservable!inner(*, Images(*), City(*, Country(*)), Reviews:Review(*, Images(*)) ),
          Amenities:Amenity(*)
        ''')
        .eq('IsAvailable', true);
  }

  getPackagesQuery() {
    return _client
        .from('Package')
        .select('''
          *, 
          Reservable!inner(*, Images(*), City(*, Country(*)), Reviews:Review(*, Images(*)) ), 
          PackageHotelOptions(*), 
          PlaceToVisitPackage(*),
          TourismCompany(*),
          DestinationCities:City(*, Country(*))
        ''')
        .eq('Status', 'Active');
  }

  getPropertiesQuery() {
    return _client
        .from('Facility')
        .select(''' 
          *, 
          Provider!inner(ProviderName),
          Rentals!inner(*), 
          Reservable!inner(
            *,
            Images(*),
            City(*, Country(*)),
            Reviews:Review(
              ReviewID,
              UserID,
              EntityID,
              ReviewText,
              Rating,
              Date,
              Images(*)
            )
          ),
          Amenities:Amenity(*)
          ''')
        .eq('IsAvailable', true);
  }

  // Hotel Operations
  Future<List<Hotel>> getHotels() async {
    try {
      final response = await getHotelsQuery();
      return (response as List)
          .map((json) => Hotel.fromMap(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error in getHotels: $e');
      return [];
    }
  }

  Future<Hotel> getHotel(String id) async {
    final response = await getHotelsQuery().eq('EntityID', id).single();
    return Hotel.fromMap(response);
  }

  Future<void> createHotel(Hotel hotel) async {
    final facilityData = hotel.toMap();
    final hotelData = {'starsNum': hotel.starsNumber};

    await _client.from('facility').insert(facilityData);
    await _client.from('hotel').insert({'facilityId': hotel.id, ...hotelData});
  }

  Future<void> updateHotel(Hotel hotel) async {
    final facilityData = hotel.toMap();
    final hotelData = {'starsNum': hotel.starsNumber};

    await _client.from('facility').update(facilityData).eq('id', hotel.id);
    await _client.from('hotel').update(hotelData).eq('facilityId', hotel.id);
  }

  Future<void> deleteHotel(String id) async {
    await _client.from('facility').delete().eq('id', id);
  }

  // Package Operations
  Future<List<Package>> getPackages() async {
    try {
      final response = await getPackagesQuery();
      return (response as List)
          .map((json) => Package.fromMap(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error in getPackages: $e');
      return [];
    }
  }

  Future<Package> getPackage(String id) async {
    final response = await getPackagesQuery().eq('EntityID', id).single();
    return Package.fromMap(response);
  }

  Future<void> createPackage(Package package) async {
    final packageData = package.toMap();
    await _client.from('package').insert(packageData);

    // Insert hotel options
    for (var hotelId in package.hotelOptions) {
      await _client.from('packageHotelOptions').insert({
        'packageId': package.id,
        'facilityId': hotelId,
      });
    }

    // Insert places to visit
    for (var placeId in package.placesToVisit) {
      await _client.from('placeToVisitPackage').insert({
        'packageId': package.id,
        'placeId': placeId,
      });
    }
  }

  Future<void> updatePackage(Package package) async {
    final packageData = package.toMap();
    await _client.from('package').update(packageData).eq('id', package.id);

    // Update hotel options
    await _client
        .from('packageHotelOptions')
        .delete()
        .eq('packageId', package.id);
    for (var hotelId in package.hotelOptions) {
      await _client.from('packageHotelOptions').insert({
        'packageId': package.id,
        'facilityId': hotelId,
      });
    }

    // Update places to visit
    await _client
        .from('placeToVisitPackage')
        .delete()
        .eq('packageId', package.id);
    for (var placeId in package.placesToVisit) {
      await _client.from('placeToVisitPackage').insert({
        'packageId': package.id,
        'placeId': placeId,
      });
    }
  }

  Future<void> deletePackage(String id) async {
    await _client.from('package').delete().eq('id', id);
  }

  // Rental Property Operations
  Future<List<Property>> getProperties() async {
    try {
      final response = await getPropertiesQuery();
      return (response as List)
          .map((json) => Property.fromMap(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error in getProperties: $e');
      return [];
    }
  }

  Future<Property> getProperty(String id) async {
    final response = await getPropertiesQuery().eq('EntityID', id).single();
    return Property.fromMap(response);
  }

  Future<void> createProperty(Property property) async {
    try {
      final reservableData = {
        'EntityID': property.id,
        'CityID': property.city?.cityID,
        'EntityTypeID': '9253681e-de97-45eb-b2a4-0c44b51d7794',
        'Price': property.price,
        'EntityName': property.name,
        'MainImage': property.mainImage,
      };

      final facilityData = {
        'EntityID': property.id,
        'ProviderID': property.provider,
        'MobileNumber': property.mobileNumber,
        'IsAvailable': property.isAvailable,
        'Description': property.description,
        'Weather': property.weather,
        'LocationLink': property.locationLink,
      };
      final rentalData = {
        'EntityID': property.id,
        'SecurityDeposit': property.securityDeposit,
        'Bathrooms': property.bathrooms,
        'Bedrooms': property.bedrooms,
        'Sleeps': property.sleeps,
      };

      // Check if provider exists
      final providerResponse =
          await _client
              .from('Provider')
              .select('ProviderID')
              .eq('ProviderName', facilityData['ProviderID']!)
              .maybeSingle();

      String providerId;
      if (providerResponse == null) {
        // Provider doesn't exist, create new one
        final newProvider =
            await _client
                .from('Provider')
                .insert({'ProviderName': facilityData['ProviderID']})
                .select('ProviderID')
                .single();
        providerId = newProvider['ProviderID'];
      } else {
        providerId = providerResponse['ProviderID'];
      }

      // Add provider ID to facility data
      facilityData['ProviderID'] = providerId;
      await _client.from('Reservable').insert(reservableData);
      await _client.from('Facility').insert(facilityData);
      await _client.from('Rentals').insert(rentalData);
    } catch (e) {
      print('Error creating property: $e');
      rethrow;
    }
  }

  Future<void> updateProperty(Property property) async {
    try {
      final reservableData = {
        'Price': property.price,
        'EntityName': property.name,
        'MainImage': property.mainImage,
      };
      if (property.city?.cityID != null && property.city!.cityID.isNotEmpty) {
        reservableData['CityID'] = property.city!.cityID;
      }

      final facilityData = {
        'MobileNumber': property.mobileNumber,
        'IsAvailable': property.isAvailable,
        'Description': property.description,
        'Weather': property.weather,
        'LocationLink': property.locationLink,
      };
      final rentalData = {
        'SecurityDeposit': property.securityDeposit,
        'Bathrooms': property.bathrooms,
        'Bedrooms': property.bedrooms,
        'Sleeps': property.sleeps,
      };

      await _client
          .from('Reservable')
          .update(reservableData)
          .eq('EntityID', property.id);
      await _client
          .from('Facility')
          .update(facilityData)
          .eq('EntityID', property.id);
      await _client
          .from('Rentals')
          .update(rentalData)
          .eq('EntityID', property.id);
    } catch (e) {
      print('Error updating property: $e');
      rethrow;
    }
  }

  Future<void> deleteProperty(String id) async {
    await _client.from('Reservable').delete().eq('EntityID', id);
  }

  Future<List<Hotel>> getSavedHotels(String userId) async {
    try {
      final response = await _client
          .from('Saved')
          .select('''
            Reservable!inner(
              *,
              EntityType!inner(*),
              Facility!inner(
                *,
                Hotel!inner(*)
              ),
              City(*, Country(*)),
              Reviews:Review(*)
            )
          ''')
          .eq('UserID', userId)
          .eq('Reservable.EntityType.Name', 'Hotel');

      return (response as List)
          .map((json) => Hotel.fromMap(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error in getSavedHotels: $e');
      return [];
    }
  }

  Future<List<Package>> getSavedPackages(String userId) async {
    try {
      final response = await _client
          .from('Saved')
          .select('''
            Reservable!inner(
              *,
              EntityType!inner(*),
              Package!inner(*, TourismCompany(*)),
              City(*, Country(*))
            )
          ''')
          .eq('UserID', userId)
          .eq('Reservable.EntityType.Name', 'Package');

      return (response as List)
          .map((json) => Package.fromMap(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error in getSavedPackages: $e');
      return [];
    }
  }

  Future<List<Property>> getSavedRentalProperties(String userId) async {
    try {
      final response = await _client
          .from('Saved')
          .select('''
            Reservable!inner(
              *,
              EntityType!inner(*),
              Facility!inner(
                *,
                Rentals!inner(*)
              ),
              City(*, Country(*)),
              Reviews:Review(*)
            )
          ''')
          .eq('UserID', userId)
          .eq('Reservable.EntityType.Name', 'Property');

      return (response as List)
          .map((json) => Property.fromMap(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error in getSavedRentalProperties: $e');
      return [];
    }
  }

  Future<List<Property>> getUserRents(String userID) async {
    try {
      // Get the current user's name from metadata

      final user = await getUserData(userID);

      final response = await getPropertiesQuery().eq(
        'Provider.ProviderName',
        user.name,
      );

      return (response as List)
          .map((json) => Property.fromMap(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error in getUserRents: $e'); // Debug log
      rethrow; // Rethrow to handle in the UI
    }
  }

  Future<void> addReview(Review review) async {
    final now = DateTime.now().toUtc().toIso8601String();

    try {
      // Step 1: Insert into Review
      final reviewData = {
        'ReviewID': review.reviewID,
        'UserID': review.userID,
        'EntityID': review.entityID,
        'ReviewText': review.reviewText,
        'Rating': review.rating,
        'Date': now,
      };

      await _client.from('Review').insert(reviewData);

      // Step 2: Insert related Images (if any)
      if (review.imagesUrl.isNotEmpty) {
        final imageDataList =
            review.imagesUrl
                .map(
                  (url) => {
                    'ImageID': const Uuid().v4(),
                    'EntityID': review.entityID,
                    'ImageURL': url,
                    'ReviewID': review.reviewID,
                  },
                )
                .toList();

        await _client.from('Images').insert(imageDataList);
      }
    } catch (e) {
      print('Error in addReview: $e');
      rethrow;
    }
  }

  Future<List<Country>> getCountries() async {
    try {
      final response = await _client.from('Country').select();
      return (response as List)
          .map((json) => Country.fromMap(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting countries: $e');
      rethrow;
    }
  }

  Future<List<City>> getCities() async {
    final response = await _client.from('City').select();
    return (response as List)
        .map((json) => City.fromMap(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<City>> getCitiesByCountry(String countryId) async {
    try {
      final response = await _client
          .from('City')
          .select()
          .eq('CountryID', countryId)
          .order('CityName');

      return (response as List).map((city) => City.fromMap(city)).toList();
    } catch (e) {
      print('Error getting cities: $e');
      rethrow;
    }
  }

  Future<Country?> getCountryByCity(String cityId) async {
    try {
      final response =
          await _client
              .from('City')
              .select('Country(*)')
              .eq('CityID', cityId)
              .single();

      if (response['Country'] == null) {
        return null;
      }

      return Country.fromMap(response['Country'] as Map<String, dynamic>);
    } catch (e) {
      print('Error fetching country for city: $e');
      return null;
    }
  }

  Future<List<Currency>> getCurrencies() async {
    final response = await _client.from('Currency').select();
    return (response as List)
        .map((json) => Currency.fromMap(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<NotificationType>> getNotificationTypes() async {
    try {
      final response = await _client.from('NotificationType').select();

      final types =
          (response as List)
              .map(
                (json) =>
                    NotificationType.fromMap(json as Map<String, dynamic>),
              )
              .toList();

      return types;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<NotificationPreferences>> getNotificationPreferences(
    String userId,
  ) async {
    try {
      final response = await _client
          .from('UserNotificationPreferences')
          .select('*, NotificationType(*)')
          .eq('UserID', userId);

      final prefs =
          (response as List)
              .map(
                (json) => NotificationPreferences.fromMap(
                  json as Map<String, dynamic>,
                ),
              )
              .toList();

      return prefs;
    } catch (e) {
      print('Error fetching notification preferences: $e'); // Debug log
      rethrow;
    }
  }

  Future<void> updateNotificationPreference(
    NotificationPreferences prefs,
  ) async {
    try {
      // First check if the preference exists
      final existing =
          await _client
              .from('UserNotificationPreferences')
              .select()
              .eq('UserID', prefs.userId)
              .eq('NotificationTypeID', prefs.notificationTypeId)
              .maybeSingle();

      if (existing == null) {
        // If it doesn't exist, insert it
        await _client.from('UserNotificationPreferences').insert(prefs.toMap());
      } else {
        // If it exists, update it
        await _client
            .from('UserNotificationPreferences')
            .update(prefs.toMap())
            .eq('UserID', prefs.userId)
            .eq('NotificationTypeID', prefs.notificationTypeId);
      }
    } catch (e) {
      print('Error updating notification preference: $e'); // Debug log
      rethrow;
    }
  }

  Future<void> markNotificationAsRead(
    String notificationId,
    String userId,
  ) async {
    await _client
        .from('UserNotification')
        .update({'IsRead': true, 'ReadAt': DateTime.now().toIso8601String()})
        .eq('NotificationID', notificationId)
        .eq('UserID', userId);
  }

  void listenForNotifications(String userId) async {
    _client
        .channel('public:UserNotification')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'UserNotification',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'UserID',
            value: userId,
          ),
          callback: (payload) async {
            final userNotification = payload.newRecord;
            final notificationId = userNotification['NotificationID'] as String;

            // Get the notification details
            final notificationResponse =
                await _client
                    .from('Notifications')
                    .select('*, NotificationType(*)')
                    .eq('NotificationID', notificationId)
                    .single();

            final notification = notificationResponse;
            final notificationType =
                notification['NotificationType'] as Map<String, dynamic>;

            // Get latest preferences
            final currentPrefs = await getNotificationPreferences(userId);
            final typePref = currentPrefs.firstWhere(
              (p) =>
                  p.notificationTypeId ==
                  notificationType['NotificationTypeID'],
              orElse:
                  () => NotificationPreferences(
                    notificationTypeId: notificationType['NotificationTypeID'],
                    userId: userId,
                    isOn: true,
                  ),
            );

            if (typePref.isOn) {
              showLocalNotification(
                title: notification['Title'] ?? 'Notification',
                body: notification['Body'] ?? '',
              );
            }
          },
        )
        .subscribe();
  }

  Future<TravelUser> getUserData(String userId) async {
    try {
      final response =
          await _client.from('User').select('*').eq('UserID', userId).single();

      return TravelUser.fromMap(response);
    } catch (e) {
      print('Error fetching user data: $e');
      rethrow;
    }
  }

  Future<void> updateUserData(TravelUser user) async {
    try {
      await _client
          .from('User')
          .update({
            'Name': user.name,
            'MobileNumber': user.mobileNumber,
            'Address': user.address,
            'Gender': user.gender,
            'DateOfBirth': user.dateOfBirth!.toIso8601String(),
            'Username': user.username,
            'ProfilePic': user.profilePic,
            'IsBlocked': user.isBlocked,
            'IsVerified': user.isVerified,
          })
          .eq('UserID', user.userID);
    } catch (e) {
      print('Error updating user data: $e');
      rethrow;
    }
  }

  Future<void> setUserVerified(String userID) async {
    try {
      await _client
          .from('User')
          .update({'IsVerified': true})
          .eq('UserID', userID);
    } catch (e) {
      print('Error updating user data: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getUserPreferences(String userId) async {
    try {
      final response =
          await _client
              .from('User')
              .select('*, Currency(*), City(*)')
              .eq('UserID', userId)
              .single();

      return response;
    } catch (e) {
      print('Error fetching user preferences: $e');
      rethrow;
    }
  }

  Future<void> updateUserPreferences({
    required String userId,
    required String currencyId,
    required String cityId,
  }) async {
    try {
      await _client
          .from('User')
          .update({'CurrencyID': currencyId, 'CityID': cityId})
          .eq('UserID', userId);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getTransportationSchedules({
    required String locationCityId,
    required String destinationCityId,
    required List<String> transportTypes,
    String minPrice = "0",
    String maxPrice = "",
    DateTime? departureDate,
    DateTime? arrivalDate,
    String? tripType,
  }) async {
    try {
      // Convert empty or invalid price strings to valid numeric values
      double minPriceValue = double.tryParse(minPrice) ?? 0;
      double maxPriceValue = double.tryParse(maxPrice) ?? double.infinity;

      // First get the transportation IDs for the selected types
      final transportResponse = await _client
          .from('Transportation')
          .select('TransportationID')
          .filter('Name', 'in', transportTypes);

      final transportIds =
          (transportResponse as List)
              .map((t) => t['TransportationID'] as String)
              .toList();

      // Build the query for schedules
      var query = _client
          .from('Schedule')
          .select('''
            *,
            Reservable!inner(*),
            Transportation:TransportationID(*),
            DestinationCity:DestinationCityID(*)
          ''')
          .gte('Reservable.Price', minPriceValue)
          .lte('Reservable.Price', maxPriceValue)
          .eq('Reservable.CityID', locationCityId)
          .eq('DestinationCityID', destinationCityId)
          .filter('TransportationID', 'in', transportIds);

      // Add date filters if provided
      if (departureDate != null) {
        query = query.gte('DepartureTime', departureDate.toIso8601String());
      }
      if (arrivalDate != null) {
        query = query.lte('DestinationTime', arrivalDate.toIso8601String());
      }
      if (tripType != null) {
        query = query.eq('TripType', tripType);
      }

      final response = await query;

      // Enrich each schedule with origin and destination city details
      for (var schedule in response) {
        // Origin City (Reservable.CityID)
        final originCityResponse =
            await _client
                .from('City')
                .select()
                .eq('CityID', schedule['Reservable']['CityID'])
                .single();

        schedule['OriginCity'] = originCityResponse;
      }

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching transportation schedules: $e');
      rethrow;
    }
  }

  // Get user's selected currency
  Future<Currency?> getUserCurrency(String userId) async {
    try {
      final response =
          await _client
              .from('User')
              .select('CurrencyID')
              .eq('UserID', userId)
              .single();

      final currencyResponse =
          await _client
              .from('Currency')
              .select()
              .eq('CurrencyID', response['CurrencyID'])
              .single();

      return Currency.fromMap(currencyResponse);
    } catch (e) {
      print('Error fetching user currency: $e');
      return null;
    }
  }

  // Convert price from LE to selected currency
  double convertPrice(double priceInLE, String targetCurrency) {
    const double usdToLE = 55.0; // 1 USD = 55 LE
    const double eurToLE = 60.0; // 1 EUR = 60 LE (example rate)

    switch (targetCurrency) {
      case 'USD':
        return priceInLE / usdToLE;
      case 'EUR':
        return priceInLE / eurToLE;
      default:
        return priceInLE; // Return in LE if currency not supported
    }
  }

  Future<List<String>> getTourismCompanies() async {
    try {
      final response = await _client
          .from('TourismCompany')
          .select('Name')
          .eq('IsActive', true);

      final companies =
          (response as List).map((json) => json['Name'] as String).toList();

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('tourism_companies', companies);

      return companies;
    } catch (e) {
      print('Error fetching tourism companies: $e');
      // Try to load from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList('tourism_companies') ?? ['Any'];
    }
  }

  Future<List<String>> getEntityTypes() async {
    try {
      final response = await _client
          .from('EntityType')
          .select('Name')
          .neq(
            'Name',
            'Transportation',
          ); // Exclude 'Transportation' from the list
      print('Response: $response');
      final types =
          (response as List).map((json) => json['Name'] as String).toList();

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('entity_types', types);

      return types;
    } catch (e) {
      print('Error fetching entity types: $e');
      // Try to load from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList('entity_types') ??
          ['Packages', 'Hotels', 'Rentals'];
    }
  }

  Future<List<Package>> getSimilarPackages(
    String currentPackageId,
    String entityName,
  ) async {
    try {
      // Get similar packages with same EntityName but different id
      final response = await getPackagesQuery()
          .eq('Reservable.EntityName', entityName)
          .neq('EntityID', currentPackageId)
          .limit(5);

          print(response);

      return (response as List)
          .map((json) => Package.fromMap(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching similar packages: $e');
      return [];
    }
  }

  Future<List<Hotel>> getSimilarHotels(
    String currentHotelId,
    String entityName,
  ) async {
    try {
      // Get similar hotels with same EntityName but different Provider
      final response = await getHotelsQuery()
          .eq('Reservable.EntityName', entityName)
          .neq('EntityID', currentHotelId)
          .limit(5);

      return (response as List)
          .map((json) => Hotel.fromMap(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching similar hotels: $e');
      return [];
    }
  }

  Future<List<Property>> getSimilarProperties(
    String currentPropertyId,
    String entityName,
  ) async {
    try {
      // Get similar properties with same EntityName but different Provider
      final response = await getPropertiesQuery()
          .eq('Reservable.EntityName', entityName)
          .neq('EntityID', currentPropertyId)
          .limit(5);

      return (response as List)
          .map((json) => Property.fromMap(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching similar properties: $e');
      return [];
    }
  }

  Future<void> saveItem(String userId, String entityId) async {
    try {
      // First get the entity type from the Reservable table
      final reservableResponse =
          await _client
              .from('Reservable')
              .select('EntityTypeID')
              .eq('EntityID', entityId)
              .single();

      if (reservableResponse.isEmpty) {
        throw Exception('Entity not found');
      }

      await _client.from('Saved').insert({
        'SavedID': const Uuid().v4(),
        'UserID': userId,
        'EntityID': entityId,
        'Date': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error saving item: $e');
      rethrow;
    }
  }

  Future<void> unsaveItem(String userId, String entityId) async {
    try {
      await _client
          .from('Saved')
          .delete()
          .eq('UserID', userId)
          .eq('EntityID', entityId);
    } catch (e) {
      print('Error unsaving item: $e');
      rethrow;
    }
  }

  Future<bool> isItemSaved(String userId, String entityId) async {
    try {
      final response =
          await _client
              .from('Saved')
              .select()
              .eq('UserID', userId)
              .eq('EntityID', entityId)
              .maybeSingle();
      return response != null;
    } catch (e) {
      print('Error checking if item is saved: $e');
      return false;
    }
  }

  Future<List<String>> getProviders() async {
    try {
      final response = await _client.from('Provider').select('ProviderName');

      final results =
          (response as List)
              .map((json) => json['ProviderName'] as String)
              .toList();

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('providers', results);

      return results;
    } catch (e) {
      print('Error fetching providers: $e');
      // Try to load from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList('providers') ?? ['Any'];
    }
  }

  Future<List<String>> uploadReviewImages(
    List<String> imagePaths,
    String reviewId,
    String entityId,
  ) async {
    try {
      // Check if user is authenticated
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('User must be authenticated to upload images');
      }

      print('Current user ID: ${user.id}'); // Debug log
      final List<String> uploadedUrls = [];

      for (final imagePath in imagePaths) {
        try {
          final file = File(imagePath);
          // Use a simpler path structure
          final fileName =
              'review_${const Uuid().v4()}${path.extension(imagePath)}';

          // Upload file to Supabase storage
          await _client.storage.from('reviews').upload(fileName, file);

          // Get public URL for the uploaded file
          final publicUrl = _client.storage
              .from('reviews')
              .getPublicUrl(fileName);

          // Store the image URL in the Images table
          final imageData = {
            'ImageID': const Uuid().v4(),
            'ReviewID': reviewId,
            'ImageURL': publicUrl,
          };

          await _client.from('Images').insert(imageData);

          uploadedUrls.add(publicUrl);
        } catch (e) {
          print('Error processing individual image: $e');
          rethrow;
        }
      }

      return uploadedUrls;
    } on StorageException catch (e) {
      print('Storage error uploading review images: ${e.message}');
      print('Storage error details: ${e.toString()}');
      throw Exception('Failed to upload images: ${e.message}');
    } catch (e) {
      print('Error uploading review images: $e');
      print('Error details: ${e.toString()}');
      throw Exception('Failed to upload images: $e');
    }
  }

  Future<void> createReservation(Map<String, dynamic> reservationData) async {
    try {
      final response = await _client
          .from('EntityType')
          .select("EntityTypeID")
          .eq('Name', reservationData['EntityTypeID']);
      reservationData['EntityTypeID'] = response[0]['EntityTypeID'];
      await _client.from('Reservation').insert(reservationData);
    } catch (e) {
      print('Error creating reservation: $e');
      rethrow;
    }
  }

  Future<List<Hotel>> getPackageHotelOptions(String packageId) async {
    try {
      final response = await _client
          .from('Package')
          .select('''
            PackageHotelOptions(
                Price,
                Hotel(
                  EntityID,
                  Facility!inner(
                    *,
                    Reservable!inner(*)
                  )
                )
              )
            ''')
          .eq('EntityID', packageId);

      if (response.isEmpty) {
        return [];
      }

      return response[0]['PackageHotelOptions']
          .map<Hotel>((option) => Hotel.fromMap(option as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching package hotel options: $e');
      return [];
    }
  }

  Future<List<DetailItem>> getRecentTrips(String userId) async {
    try {
      final response = await _client
          .from('Reservation')
          .select('''
            *,
            Reservable!inner(
              *,
              EntityType!inner(*),
              Facility(*, Hotel(*), Rentals(*)),
              Package(*, TourismCompany(*)),
              City(*, Country(*)),
              Reviews:Review(*)
            )
          ''')
          .eq('UserID', userId)
          .eq('Status', 'Confirmed')
          .order('Date', ascending: false)
          .limit(2);

      return (response as List)
          .map((reservation) {
            final reservable = reservation as Map<String, dynamic>;
            final entityType = reservable['Reservable']?['EntityType']?['Name'];

            if (entityType == 'Package') {
              return Package.fromMap(reservable);
            } else if (entityType == 'Hotel') {
              return Hotel.fromMap(reservable);
            } else if (entityType == 'Property') {
              return Property.fromMap(reservable);
            }
            return null;
          })
          .whereType<DetailItem>() // Remove nulls, enforce type
          .toList();
    } catch (e) {
      print('Error fetching recent trips: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getUserRewards(String userId) async {
    try {
      final response = await _client
          .from('Reservation')
          .select()
          .eq('UserID', userId);

      int totalTrips = response.length;
      double totalSpent = 0;

      for (var reservation in response) {
        totalSpent += (reservation['TotalPrice'] as num).toDouble();
      }

      // Calculate points: 1 point for every 4 Egyptian pounds
      int totalPoints = (totalSpent / 4).floor();

      return {'totalTrips': totalTrips, 'totalPoints': totalPoints};
    } catch (e) {
      print('Error calculating user rewards: $e');
      return {'totalTrips': 0, 'totalPoints': 0};
    }
  }

  Future<String> uploadProfilePicture(String imagePath) async {
    try {
      // Check if user is authenticated
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('User must be authenticated to upload profile picture');
      }

      final file = File(imagePath);
      final fileName = 'profile_${user.id}${path.extension(imagePath)}';

      // Upload file to Supabase storage
      await _client.storage.from('profilepic').upload(fileName, file);

      // Get public URL for the uploaded file
      final publicUrl = _client.storage
          .from('profilepic')
          .getPublicUrl(fileName);

      // Update user's profile picture in the database
      await _client
          .from('User')
          .update({'ProfilePic': publicUrl})
          .eq('UserID', user.id);

      return publicUrl;
    } on StorageException catch (e) {
      print('Storage error uploading profile picture: ${e.message}');
      throw Exception('Failed to upload profile picture: ${e.message}');
    } catch (e) {
      print('Error uploading profile picture: $e');
      throw Exception('Failed to upload profile picture: $e');
    }
  }

  // Get hotels by city
  Future<List<Hotel>> getHotelsByCity(String cityId) async {
    try {
      final response = await getHotelsQuery().eq('Reservable.CityID', cityId);
      return (response as List).map((hotel) => Hotel.fromMap(hotel)).toList();
    } catch (e) {
      print('Error getting hotels: $e');
      rethrow;
    }
  }

  // Get places by city
  Future<Map<String, String>> getPlacesByCity(String cityId) async {
    try {
      final response = await _client
          .from('PlaceToVisit')
          .select('Name, Description')
          .eq('CityID', cityId)
          .order('Name');

      return Map.fromEntries(
        (response as List).map(
          (place) => MapEntry(
            place['Name'] as String,
            place['Description'] as String? ?? '',
          ),
        ),
      );
    } catch (e) {
      print('Error getting places: $e');
      rethrow;
    }
  }

  // Find similar packages based on user selections
  Future<Package?> findSimilarPackage({
    required String cityId,
    required String hotelId,
    required List<String> placeNames,
    required DateTime fromDate,
    required DateTime toDate,
    String? provider,
  }) async {
    try {
      // Get packages that match the city and date range
      final response = await getPackagesQuery()
          .eq('Reservable.CityID', cityId)
          .gte('StartDate', fromDate.toIso8601String())
          .lte('EndDate', toDate.toIso8601String())
          .order('StartDate');

      if (response == null || response.isEmpty) {
        print('No packages found matching the criteria');
        return null;
      }

      // Convert response to Package objects
      final packages =
          (response as List)
              .map((json) {
                try {
                  return Package.fromMap(json as Map<String, dynamic>);
                } catch (e) {
                  print('Error converting package: $e');
                  return null;
                }
              })
              .where((package) => package != null)
              .cast<Package>()
              .toList();

      if (packages.isEmpty) {
        print('No valid packages found after conversion');
        return null;
      }

      // Score each package based on similarity
      var bestMatch = packages.first;
      var bestScore = 0;

      for (var package in packages) {
        var score = 0;

        // Check hotel match
        if (package.hotelOptions.contains(hotelId)) {
          score += 3;
        }

        // Check places match
        for (var placeName in placeNames) {
          if (package.placesToVisit.any((place) => place == placeName)) {
            score += 1;
          }
        }

        // Check tourism company match
        if (provider != null && package.provider == provider) {
          score += 2;
        }

        // Check date range match
        final packageDuration =
            package.endDate.difference(package.startDate).inDays;
        final userDuration = toDate.difference(fromDate).inDays;
        if (packageDuration == userDuration) {
          score += 2;
        }

        if (score > bestScore) {
          bestScore = score;
          bestMatch = package;
        }
      }

      print('Found best match with score: $bestScore');
      return bestMatch;
    } catch (e) {
      print('Error finding similar package: $e');
      return null;
    }
  }

  Future<void> saveCustomizedPackageRequest({
    required String cityId,
    required String hotelId,
    required List<String> placeNames,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    try {
      // Generate UUIDs for the new entities
      final reservableId = const Uuid().v4();

      // First create the Reservable entry
      await _client.from('Reservable').insert({
        'EntityID': reservableId,
        'CityID': cityId,
        'EntityTypeID': '63bcd6e9-6a84-47aa-958b-a9fbfe137492',
        'EntityName': 'Customized Package',
        'Price': 0, // This will be calculated later
      });

      // Then create the Package entry
      await _client.from('Package').insert({
        'EntityID': reservableId,
        'Description': 'A customized package created by the user',
        'StartDate': fromDate.toIso8601String(),
        'EndDate': toDate.toIso8601String(),
        'Days': toDate.difference(fromDate).inDays,
        'Nights': toDate.difference(fromDate).inDays - 1,
        'Status': 'Archived',
        'CreatedAt': DateTime.now().toIso8601String(),
      });

      // Create the CustomizedPackage entry
      await _client.from('CustomizedPackage').insert({
        'EntityID': reservableId,
        'RequestedBy': _client.auth.currentUser?.id,
      });

      // Add places to the package
      for (final placeName in placeNames) {
        // First get the place ID from the name
        final placeResponse =
            await _client
                .from('PlaceToVisit')
                .select('PlaceID')
                .eq('Name', placeName)
                .eq('CityID', cityId)
                .single();

        if (placeResponse.isNotEmpty) {
          await _client.from('PlaceToVisitPackage').insert({
            'PlaceID': placeResponse['PlaceID'],
            'EntityID': reservableId,
          });
        }
      }

      // Add hotel option
      await _client.from('PackageHotelOptions').insert({
        'PackageID': reservableId,
        'EntityID': hotelId,
        'Price': 0, // This will be calculated later
      });
    } catch (e) {
      print('Error saving customized package request: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    try {
      final response = await _client
          .from('PaymentMethod')
          .select()
          .eq('IsActive', true);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching payment methods: $e');
      return [];
    }
  }

  Future<void> createPayment({
    required String userId,
    required String currencyId,
    required String reservationId,
    required String paymentMethodId,
    required double amount,
    double discountApplied = 0,
  }) async {
    try {
      final paymentId = const Uuid().v4();
      // Create payment record
      final paymentData = {
        'PaymentID': paymentId,
        'UserID': userId,
        'CurrencyID': currencyId, // Default to LE currency
        'ReservationID': reservationId,
        'TotalCost': amount,
        'PaymentStatus': 'Paid',
        'PaymentDate': DateTime.now().toIso8601String(),
        'DiscountApplied': discountApplied,
      };

      // Create payment method record
      final paymentMethodData = {
        'PaymentID': paymentId,
        'PaymentMethodID': paymentMethodId,
        'Amount': amount,
      };

      // Insert payment records
      await _client.from('Payment').insert(paymentData);
      await _client.from('PaymentPerMethod').insert(paymentMethodData);

      // Update reservation status to Confirmed
      await _client
          .from('Reservation')
          .update({'Status': 'Confirmed'})
          .eq('ReservationID', reservationId);
    } catch (e) {
      print('Error creating payment: $e');
      rethrow;
    }
  }

  // Add amenity-related functions
  Future<List<Amenity>> getAmenities() async {
    try {
      final response = await _client
          .from('Amenity')
          .select()
          .order('AmenityName');
      return (response as List)
          .map((amenity) => Amenity.fromMap(amenity))
          .toList();
    } catch (e) {
      print('Error getting amenities: $e');
      rethrow;
    }
  }

  Future<Amenity> addAmenity(Amenity amenity) async {
    try {
      final response =
          await _client
              .from('Amenity')
              .insert({
                'AmenityName': amenity.amenityName,
                'AmenityDescription': amenity.amenityDescription,
                'AmenityIcon': amenity.amenityIcon,
              })
              .select()
              .single();
      return Amenity.fromMap(response);
    } catch (e) {
      print('Error adding amenity: $e');
      rethrow;
    }
  }

  Future<void> addFacilityAmenity({
    required String facilityId,
    required String amenityId,
  }) async {
    try {
      await _client.from('FacilityAmenity').insert({
        'EntityID': facilityId,
        'AmenityID': amenityId,
      });
    } catch (e) {
      print('Error adding facility amenity: $e');
      rethrow;
    }
  }

  Future<void> removeFacilityAmenity({
    required String facilityId,
    required String amenityId,
  }) async {
    try {
      await _client
          .from('FacilityAmenity')
          .delete()
          .eq('EntityID', facilityId)
          .eq('AmenityID', amenityId);
    } catch (e) {
      print('Error removing facility amenity: $e');
      rethrow;
    }
  }

  Future<List<String>> uploadPreviewImages(
    List<File> images,
    String entityId,
  ) async {
    try {
      // Check if user is authenticated
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('User must be authenticated to upload images');
      }

      final List<String> uploadedUrls = [];

      for (final image in images) {
        try {
          // Generate a unique filename
          final fileName =
              'preview_${const Uuid().v4()}${path.extension(image.path)}';

          // Upload file to Supabase storage
          await _client.storage.from('preview').upload(fileName, image);

          // Get public URL for the uploaded file
          final publicUrl = _client.storage
              .from('preview')
              .getPublicUrl(fileName);

          // Store the image URL in the Images table
          final imageData = {
            'ImageID': const Uuid().v4(),
            'EntityID': entityId,
            'ImageURL': publicUrl,
          };

          await _client.from('Images').insert(imageData);

          uploadedUrls.add(publicUrl);
        } catch (e) {
          print('Error processing individual image: $e');
          rethrow;
        }
      }

      return uploadedUrls;
    } on StorageException catch (e) {
      print('Storage error uploading preview images: ${e.message}');
      throw Exception('Failed to upload images: ${e.message}');
    } catch (e) {
      print('Error uploading preview images: $e');
      throw Exception('Failed to upload images: $e');
    }
  }

  Future<void> deleteImage(String imageId) async {
    try {
      await _client.from('Images').delete().eq('ImageID', imageId);
    } catch (e) {
      print('Error deleting image: $e');
      rethrow;
    }
  }

  Future<String> uploadMainImage(File image) async {
    try {
      // Check if user is authenticated
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('User must be authenticated to upload images');
      }

      // Generate a unique filename
      final fileName = 'main_${const Uuid().v4()}${path.extension(image.path)}';

      // Upload file to Supabase storage
      await _client.storage.from('mainimages').upload(fileName, image);

      // Get public URL for the uploaded file
      final publicUrl = _client.storage
          .from('mainimages')
          .getPublicUrl(fileName);

      return publicUrl;
    } on StorageException catch (e) {
      print('Storage error uploading main image: ${e.message}');
      throw Exception('Failed to upload main image: ${e.message}');
    } catch (e) {
      print('Error uploading main image: $e');
      throw Exception('Failed to upload main image: $e');
    }
  }
}
