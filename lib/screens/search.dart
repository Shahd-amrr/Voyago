import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/package.dart';
import '../models/hotel.dart';
import '../models/RentalProperty.dart';
import '../cards/hotelCard.dart';
import '../cards/packageCard.dart';
import '../cards/propertyCard.dart';
import '../database/supabase_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isLoading = false;

  Map<String, dynamic>? _filters;
  List<String> _availableTypes = [];

  List<Package> _packageResults = [];
  List<Hotel> _hotelResults = [];
  List<Property> _rentalResults = [];

  @override
  void initState() {
    super.initState();
    _searchController.text = '';
    _loadEntityTypes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEntityTypes() async {
    try {
      final types = await SupabaseService().getEntityTypes();
      setState(() {
        _availableTypes = types;
        _filters = {
          'types': types, // Initialize with all types selected
        };
      });
      _performSearch();
    } catch (e) {
      print('Error loading entity types: $e');
      // Use default types if database connection fails
      setState(() {
        _availableTypes = ['Packages', 'Hotels', 'Rentals'];
        _filters = {'types': _availableTypes};
      });
      _performSearch();
    }
  }

  void _performSearch() {
    setState(() {
      _isLoading = true;
      _searchQuery = _searchController.text.toLowerCase();
    });

    _fetchPackages();
    _fetchHotels();
    _fetchRentals();

    setState(() {
      _isLoading = false;
    });
  }

  void _fetchPackages() async {
    setState(() => _isLoading = true);
    final minPrice =
        _filters?['minPrice'] != null
            ? double.tryParse(_filters!['minPrice'])
            : 0.0;
    final maxPrice =
        _filters?['maxPrice'] != null
            ? double.tryParse(_filters!['maxPrice'])
            : double.infinity;
    final minDays =
        _filters?['days'] != null ? int.tryParse(_filters!['days']) : null;
    final types = _filters?['types'] as List<String>?;
    final tourismCompany = _filters?['tourismCompany'] as String?;

    try {
      final packages = await SupabaseService().searchPackages(
        query: _searchQuery,
        minPrice: minPrice,
        maxPrice: maxPrice,
        minDays: minDays,
        types: types,
        tourismCompany: tourismCompany,
      );
      packages.forEach((package) {
        print('Package ID: ${package.id}');
        print('Package Name: ${package.name}');
        print('Package Provider: ${package.provider}');
        print('Package Duration: ${package.duration}');
        print('Package Main Image: ${package.mainImage}');
        print('------------------------');
      });
      setState(() {
        _packageResults = packages;
      });
    } catch (e) {
      print('Error fetching packages: $e');
      // Optionally show an error message to the user
    }
  }

  void _fetchHotels() async {
    setState(() => _isLoading = true);
    final minPrice =
        _filters?['minPrice'] != null
            ? double.tryParse(_filters!['minPrice'])
            : 0.0;
    final maxPrice =
        _filters?['maxPrice'] != null
            ? double.tryParse(_filters!['maxPrice'])
            : double.infinity;
    final minDays =
        _filters?['days'] != null ? int.tryParse(_filters!['days']) : null;
    final types = _filters?['types'] as List<String>?;

    try {
      final hotels = await SupabaseService().searchHotels(
        query: _searchQuery,
        minPrice: minPrice,
        maxPrice: maxPrice,
        minDays: minDays,
        types: types,
      );
      setState(() {
        _hotelResults = hotels;
      });
    } catch (e) {
      print('Error fetching hotels: $e');
      // Optionally show an error message to the user
    }
  }

  void _fetchRentals() async {
    setState(() => _isLoading = true);
    final minPrice =
        _filters?['minPrice'] != null
            ? double.tryParse(_filters!['minPrice'])
            : 0.0;
    final maxPrice =
        _filters?['maxPrice'] != null
            ? double.tryParse(_filters!['maxPrice'])
            : double.infinity;
    final minDays =
        _filters?['days'] != null ? int.tryParse(_filters!['days']) : null;
    final types = _filters?['types'] as List<String>?;

    try {
      final rentals = await SupabaseService().searchProperties(
        query: _searchQuery,
        minPrice: minPrice,
        maxPrice: maxPrice,
        minDays: minDays,
        types: types,
      );
      setState(() {
        _rentalResults = rentals;
      });
    } catch (e) {
      print('Error fetching rentals: $e');
      // Optionally show an error message to the user
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 22.0, left: 16, right: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.purple[300]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, color: Colors.purple[300]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search destinations',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 15),
                        ),
                        onSubmitted: (_) => _performSearch(),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.tune, color: Colors.purple[400]),
                      onPressed: () async {
                        final result = await context.push<Map<String, dynamic>>(
                          '/filters',
                        );
                        if (result != null && mounted) {
                          setState(() {
                            _filters = result;
                          });
                          _performSearch();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child:
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SingleChildScrollView(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_packageResults.isNotEmpty) ...[
                              _sectionTitle('Packages'),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _packageResults.length,
                                itemBuilder: (context, index) {
                                  final pkg = _packageResults[index];
                                  return PackageCard(
                                    id: pkg.id,
                                    image: pkg.mainImage,
                                    title: pkg.name,
                                    top: pkg.provider,
                                    buttom: pkg.duration,
                                    onTap: () {
                                      context.push(
                                        '/details/${pkg.id}/Package',
                                      );
                                    },
                                  );
                                },
                              ),
                            ],
                            if (_hotelResults.isNotEmpty) ...[
                              _sectionTitle('Hotels'),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _hotelResults.length,
                                itemBuilder: (context, index) {
                                  final hotel = _hotelResults[index];
                                  return HotelCard(
                                    id: hotel.id,
                                    image: hotel.mainImage,
                                    rating: hotel.rating,
                                    title: hotel.name,
                                    subTitle: hotel.address,
                                    onTap: () {
                                      context.push(
                                        '/details/${hotel.id}/Hotel',
                                      );
                                    },
                                  );
                                },
                              ),
                            ],
                            if (_rentalResults.isNotEmpty) ...[
                              _sectionTitle('Rentals'),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _rentalResults.length,
                                itemBuilder: (context, index) {
                                  final rental = _rentalResults[index];
                                  return PropertyCard(
                                    id: rental.id,
                                    mainImage: rental.mainImage,
                                    name: rental.name,
                                    locationLink: rental.locationLink,
                                    price: rental.price,
                                    bathrooms: rental.bathrooms,
                                    bedrooms: rental.bedrooms,
                                    sleeps: rental.sleeps,
                                    rating: rental.rating,
                                    onTap: () {
                                      context.push(
                                        '/details/${rental.id}/Property',
                                      );
                                    },
                                  );
                                },
                              ),
                            ],
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, top: 24.0, bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.purple[700],
        ),
      ),
    );
  }
}
