import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/package.dart';
import '../models/hotel.dart';
import '../models/RentalProperty.dart';
import '../database/dummyData.dart';
import '../cards/hotelCard.dart';
import '../cards/packageCard.dart';
import '../cards/propertyCard.dart';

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

  List<Package> _packageResults = [];
  List<Hotel> _hotelResults = [];
  List<Property> _rentalResults = [];

  @override
  void initState() {
    super.initState();
    _searchController.text = '';
    _performSearch();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch() {
    setState(() {
      _isLoading = true;
      _searchQuery = _searchController.text.toLowerCase();
    });

    _fetchPackages();
    _fetchHotels();
    _fetchRentals();
  }

  void _fetchPackages() async {
    await Future.delayed(const Duration(milliseconds: 500));

    final filtered =
        DummyData.dummyPackages.where((pkg) {
          if (_searchQuery.isNotEmpty &&
              pkg.name.toLowerCase().contains(_searchQuery) &&
              pkg.provider.toLowerCase().contains(_searchQuery))
            return false;

          if (_filters?['types'] != null &&
              !_filters!['types'].contains('Packages'))
            return false;

          if (_filters?['tourismCompany'] != null &&
              pkg.provider != _filters!['tourismCompany'])
            return false;

          if (_filters?['days'] != null &&
              pkg.duration as double < _filters!['days'])
            return false;

          if (_filters?['priceRange'] != null &&
              (pkg.price < _filters!['priceRange'][0] ||
                  pkg.price > _filters!['priceRange'][1]))
            return false;

          return true;
        }).toList();

    setState(() {
      _packageResults = filtered;
    });
  }

  void _fetchHotels() async {
    await Future.delayed(const Duration(milliseconds: 700));

    final filtered =
        DummyData.dummyHotels.where((hotel) {
          if (_searchQuery.isNotEmpty &&
              hotel.name.toLowerCase().contains(_searchQuery) &&
              hotel.address.toLowerCase().contains(_searchQuery))
            return false;

          if (_filters?['types'] != null &&
              !_filters!['types'].contains('Hotels'))
            return false;

          if (_filters?['priceRange'] != null &&
              (hotel.price < _filters!['priceRange'][0] ||
                  hotel.price > _filters!['priceRange'][1]))
            return false;

          if (_filters?['days'] != null &&
              /*hotel.minStayDays*/ 1 < _filters!['days'])
            return false;

          return true;
        }).toList();

    setState(() {
      _hotelResults = filtered;
      _isLoading = false;
    });
  }

  void _fetchRentals() async {
    await Future.delayed(const Duration(milliseconds: 600));

    final filtered =
        DummyData.dummyProperties.where((rental) {
          if (_searchQuery.isNotEmpty &&
              rental.name.toLowerCase().contains(_searchQuery) &&
              rental.address.toLowerCase().contains(_searchQuery))
            return false;

          if (_filters?['types'] != null &&
              !_filters!['types'].contains('Rentals'))
            return false;

          if (_filters?['priceRange'] != null &&
              (rental.price < _filters!['priceRange'][0] ||
                  rental.price > _filters!['priceRange'][1]))
            return false;

          if (_filters?['days'] != null &&
              /*rental.minimumStay*/ 1 < _filters!['days'])
            return false;

          return true;
        }).toList();

    setState(() {
      _rentalResults = filtered;
    });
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
