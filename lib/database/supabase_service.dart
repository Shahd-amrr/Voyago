import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:voyago/models/user.dart';
import '../models/hotel.dart';
import '../models/package.dart';
import '../models/RentalProperty.dart';
import '../models/review.dart';
import '../models/currency.dart';
import '../models/country.dart';
import '../models/city.dart';
import '../models/notificationsPreferences.dart';
import '../models/notificationType.dart';
import '../functions/notificationHelper.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // Hotel Operations
  Future<List<Hotel>> getHotels() async {
    final response = await _client
        .from('Facility')
        .select(
          '*, Hotel(*), Reviews:Review(*), Images:Images(*), Amenities:Amentity(*), City(*, Country(*))',
        )
        .eq('IsAvailable', true);

    return (response as List)
        .map((json) => Hotel.fromMap(json as Map<String, dynamic>))
        .toList();
  }

  Future<Hotel> getHotel(String id) async {
    final response =
        await _client
            .from('facility')
            .select('*, hotel!inner(*)')
            .eq('id', id)
            .single();
    return Hotel.fromMap(response);
  }

  Future<void> createHotel(Hotel hotel) async {
    final facilityData = hotel.toMap();
    final hotelData = {'starsNum': hotel.starsNum};

    await _client.from('facility').insert(facilityData);
    await _client.from('hotel').insert({'facilityId': hotel.id, ...hotelData});
  }

  Future<void> updateHotel(Hotel hotel) async {
    final facilityData = hotel.toMap();
    final hotelData = {'starsNum': hotel.starsNum};

    await _client.from('facility').update(facilityData).eq('id', hotel.id);
    await _client.from('hotel').update(hotelData).eq('facilityId', hotel.id);
  }

  Future<void> deleteHotel(String id) async {
    await _client.from('facility').delete().eq('id', id);
  }

  // Package Operations
  Future<List<Package>> getPackages() async {
    final response = await _client
        .from('package')
        .select('*, packageHotelOptions(*), placeToVisitPackage(*)')
        .eq('status', 'Active');
    return response.map((json) => Package.fromMap(json)).toList();
  }

  Future<Package> getPackage(String id) async {
    final response =
        await _client
            .from('package')
            .select('*, packageHotelOptions(*), placeToVisitPackage(*)')
            .eq('id', id)
            .single();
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
    final response = await _client
        .from('facility')
        .select('*, rentals!inner(*)')
        .eq('isAvailable', true);
    return response.map((json) => Property.fromMap(json)).toList();
  }

  Future<Property> getProperty(String id) async {
    final response =
        await _client
            .from('facility')
            .select('*, rentals!inner(*)')
            .eq('id', id)
            .single();
    return Property.fromMap(response);
  }

  Future<void> createProperty(Property property) async {
    final facilityData = property.toMap();
    final rentalData = {
      'securityDeposit': property.securityDeposit,
      'bedrooms': property.bedrooms,
      'sleeps': property.sleeps,
      'bathrooms': property.bathrooms,
    };

    await _client.from('facility').insert(facilityData);
    await _client.from('rentals').insert({
      'facilityId': property.id,
      ...rentalData,
    });
  }

  Future<void> updateProperty(Property property) async {
    final facilityData = property.toMap();
    final rentalData = {
      'securityDeposit': property.securityDeposit,
      'bedrooms': property.bedrooms,
      'sleeps': property.sleeps,
      'bathrooms': property.bathrooms,
    };

    await _client.from('facility').update(facilityData).eq('id', property.id);
    await _client
        .from('rentals')
        .update(rentalData)
        .eq('facilityId', property.id);
  }

  Future<void> deleteProperty(String id) async {
    await _client.from('facility').delete().eq('id', id);
  }

  // Search Operations
  Future<List<Hotel>> searchHotels(String query) async {
    final response = await _client
        .from('facility')
        .select('*, hotel!inner(*)')
        .or('name.ilike.%$query%,country.ilike.%$query%')
        .eq('isAvailable', true);
    return response.map((json) => Hotel.fromMap(json)).toList();
  }

  Future<List<Package>> searchPackages(String query) async {
    final response = await _client
        .from('package')
        .select('*, packageHotelOptions(*), placeToVisitPackage(*)')
        .or('packageName.ilike.%$query%,country.ilike.%$query%')
        .eq('status', 'Active');
    return response.map((json) => Package.fromMap(json)).toList();
  }

  Future<List<Property>> searchProperties(String query) async {
    final response = await _client
        .from('facility')
        .select('*, rentals!inner(*)')
        .or('name.ilike.%$query%,country.ilike.%$query%')
        .eq('isAvailable', true);
    return response.map((json) => Property.fromMap(json)).toList();
  }

  Future<List<Hotel>> getSavedHotels(String userId) async {
    final response = await _client
        .from('Saved')
        .select(
          'Facility(*, Hotel(*), Reviews:Review(*), Images:Images(*), Amenities:Amentity(*), City(*, Country(*)))',
        )
        .eq('UserID', userId);

    // The response will be a list of maps, each with a 'Hotel' key
    return (response as List)
        .map((json) => Hotel.fromMap(json['Hotel'] as Map<String, dynamic>))
        .toList();
  }

  Future<List<Hotel>> getSavedPackages(String userId) async {
    final response = await _client
        .from('Saved')
        .select(
          'Facility(*, Package(*), Reviews:Review(*), Images:Images(*), Amenities:Amentity(*), City(*, Country(*)))',
        )
        .eq('UserID', userId);

    // The response will be a list of maps, each with a 'Package' key
    return (response as List)
        .map((json) => Hotel.fromMap(json['Package'] as Map<String, dynamic>))
        .toList();
  }

  Future<List<Hotel>> getSavedRentalProperties(String userId) async {
    final response = await _client
        .from('Saved')
        .select(
          'Facility(*, Rentals(*), Reviews:Review(*), Images:Images(*), Amenities:Amentity(*), City(*, Country(*)))',
        )
        .eq('UserID', userId);

    // The response will be a list of maps, each with a 'Rental' key
    return (response as List)
        .map((json) => Hotel.fromMap(json['Rental'] as Map<String, dynamic>))
        .toList();
  }

  Future<List<Property>> getUserRents(String userId) async {
    try {
      // Get the current user's name from metadata
      final currentUser = _client.auth.currentUser;
      final userName = currentUser?.userMetadata?['name'] as String?;

      if (userName == null) {
        print('No user name found in metadata');
        return [];
      }

      final response = await _client
          .from('Reservable')
          .select('Facility(*), Rentals(*), Images:Images(*)')
          .eq('Provider', userName);

      if (response == null) {
        print('No response from Supabase'); // Debug log
        return [];
      }

      final properties =
          (response as List)
              .map((json) => Property.fromMap(json as Map<String, dynamic>))
              .toList();

      return properties;
    } catch (e) {
      print('Error in getUserRents: $e'); // Debug log
      rethrow; // Rethrow to handle in the UI
    }
  }

  Future<void> addReview(Review review) async {
    final reviewId = const Uuid().v4();
    final now = DateTime.now().toUtc().toIso8601String();

    final reviewData = {
      'ReviewID': reviewId,
      'UserID': review.userID,
      'EntityID': review.entityID,
      'ReviewText': review.reviewText,
      'Rating': review.rating,
      'Date': now,
      'Images': review.imagesUrl.map((url) => {'ImageURL': url}).toList(),
    };

    await _client.from('Review').insert(reviewData);
  }

  Future<List<Country>> getCountries() async {
    final response = await _client.from('Country').select();
    return (response as List)
        .map((json) => Country.fromMap(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<City>> getCities() async {
    final response = await _client.from('City').select();
    return (response as List)
        .map((json) => City.fromMap(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<City>> getCitiesByCountry(String countryId) async {
    final response = await _client
        .from('City')
        .select()
        .eq('CountryID', countryId);
    return (response as List)
        .map((json) => City.fromMap(json as Map<String, dynamic>))
        .toList();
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

      if (response == null) {
        throw Exception('User not found');
      }

      return TravelUser(
        userID: userId,
        name: response['Name'] as String? ?? '',
        email: response['Email'] as String? ?? '',
        password: response['Password'] as String? ?? '',
        mobileNumber: response['MobileNumber'] as String? ?? '',
        address: response['Address'] as String? ?? '',
        gender: response['Gender'] as String? ?? '',
        dateOfBirth:
            response['DateOfBirth'] != null
                ? DateTime.parse(response['DateOfBirth'] as String)
                : DateTime.now(),
        username: response['Username'] as String? ?? '',
        profilePic: response['ProfilePic'] as String? ?? '',
        isBlocked: response['IsBlocked'] as bool? ?? false,
        isVerified: response['IsVerified'] as bool? ?? false,
        signedUpAt:
            response['SignedUpAt'] != null
                ? DateTime.parse(response['SignedUpAt'] as String)
                : DateTime.now(),
      );
    } catch (e) {
      print('Error fetching user data: $e');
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

      if (response == null) return null;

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
}
