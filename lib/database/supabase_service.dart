import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/hotel.dart';
import '../models/package.dart';
import '../models/RentalProperty.dart';
import '../models/review.dart';
import '../models/currency.dart';
import '../models/country.dart';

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
    final response = await _client
        .from('Facility')
        .select('*, Rentals(*), Images:Images(*)')
        .eq('Provider', userId); // or use the correct field for ownership
    return (response as List)
        .map((json) => Property.fromMap(json as Map<String, dynamic>))
        .toList();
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

  Future<List<Currency>> getCurrencies() async {
    final response = await _client.from('Currency').select();
    return (response as List)
        .map((json) => Currency.fromMap(json as Map<String, dynamic>))
        .toList();
  }
}
