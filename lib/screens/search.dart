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
  final Map<String, dynamic>? filters;

  const SearchScreen({super.key, this.filters});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isLoading = false;

  Map<String, dynamic>? _filters;
  List<String> _availableTypes = [];

  // Store all data locally
  List<Package> _allPackages = [];
  List<Hotel> _allHotels = [];
  List<Property> _allRentals = [];

  // Filtered results
  List<Package> _packageResults = [];
  List<Hotel> _hotelResults = [];
  List<Property> _rentalResults = [];

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.filters?['searchQuery'] ?? '';
    _loadEntityTypes();
    _loadAllData();
  }

  @override
  void didUpdateWidget(SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filters?['searchQuery'] != oldWidget.filters?['searchQuery']) {
      _searchController.text = widget.filters?['searchQuery'] ?? '';
      _performSearch();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    try {
      final supabaseService = SupabaseService();

      // Load all data from database
      _allPackages = await supabaseService.getPackages();
      _allHotels = await supabaseService.getHotels();
      _allRentals = await supabaseService.getProperties();

      // Initial search with no filters
      _performSearch();
    } catch (e) {
      print('Error loading data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadEntityTypes() async {
    try {
      final types = await SupabaseService().getEntityTypes();
      setState(() {
        _availableTypes = types;
        _filters = {
          'types': types,
          if (widget.filters != null) ...widget.filters!,
        };
      });
    } catch (e) {
      print('Error loading entity types: $e');
      setState(() {
        _availableTypes = ['Packages', 'Hotels', 'Rentals'];
        _filters = {'types': _availableTypes};
      });
    }
  }

  void _performSearch() {
    setState(() {
      _isLoading = true;
      _searchQuery = _searchController.text.toLowerCase();
    });

    // Filter each type
    if (_filters!['types'].contains('Package')) {
      _filterPackages();
    } else {
      setState(() => _packageResults = []);
    }

    if (_filters!['types'].contains('Hotel')) {
      _filterHotels();
    } else {
      setState(() => _hotelResults = []);
    }

    if (_filters!['types'].contains('Property')) {
      _filterRentals();
    } else {
      setState(() => _rentalResults = []);
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _filterPackages() {
    if (!_filters!['types'].contains('Package')) {
      setState(() => _packageResults = []);
      return;
    }

    var filteredPackages =
        _allPackages.where((package) {
          // Search query filter
          if (_searchQuery.isNotEmpty) {
            final nameMatch = package.name.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            );
            final addressMatch =
                package.address.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                package.destination.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                );
            if (!nameMatch && !addressMatch) {
              return false;
            }
          }

          // Price filter
          final minPrice =
              _filters?['minPrice'] != null &&
                      _filters!['minPrice'] != 'Minimum'
                  ? double.tryParse(_filters!['minPrice'])
                  : 0.0;
          final maxPrice =
              _filters?['maxPrice'] != null &&
                      _filters!['maxPrice'] != 'Maximum'
                  ? double.tryParse(_filters!['maxPrice'])
                  : double.infinity;
          if (package.price < (minPrice ?? 0) ||
              package.price > (maxPrice ?? double.infinity)) {
            return false;
          }

          // Days filter
          final days = _filters?['days'];
          if (days != null && days != 'Any') {
            final range = days.split('-');
            if (range.length == 2) {
              final minDays = int.parse(range[0]);
              final maxDays = int.parse(range[1]);
              if (int.parse(package.duration) < minDays ||
                  int.parse(package.duration) > maxDays) {
                return false;
              }
            } else if (days == '15+') {
              if (int.parse(package.duration) < 15) {
                return false;
              }
            }
          }

          // Tourism company filter
          final tourismCompany = _filters?['tourismCompany'];
          if (tourismCompany != null && tourismCompany != 'Any') {
            if (package.provider != tourismCompany) {
              return false;
            }
          }

          return true;
        }).toList();

    // Apply sorting
    final sortBy = _filters?['sortBy'];
    if (sortBy != null) {
      switch (sortBy) {
        case 'Price Low to High':
          filteredPackages.sort((a, b) => a.price.compareTo(b.price));
          break;
        case 'Price High to Low':
          filteredPackages.sort((a, b) => b.price.compareTo(a.price));
          break;
        case 'Rating High to Low':
          filteredPackages.sort((a, b) => b.rating.compareTo(a.rating));
          break;
      }
    }

    setState(() => _packageResults = filteredPackages);
  }

  void _filterHotels() {
    var filteredHotels =
        _allHotels.where((hotel) {
          // Search query filter
          if (_searchQuery.isNotEmpty) {
            final nameMatch = hotel.name.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            );
            final addressMatch = hotel.address.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            );
            if (!nameMatch && !addressMatch) {
              return false;
            }
          }

          // Price filter
          final minPrice =
              _filters?['minPrice'] != null &&
                      _filters!['minPrice'] != 'Minimum'
                  ? double.tryParse(_filters!['minPrice'])
                  : 0.0;
          final maxPrice =
              _filters?['maxPrice'] != null &&
                      _filters!['maxPrice'] != 'Maximum'
                  ? double.tryParse(_filters!['maxPrice'])
                  : double.infinity;
          if (hotel.price < (minPrice ?? 0) ||
              hotel.price > (maxPrice ?? double.infinity)) {
            return false;
          }

          // Provider filter
          final provider = _filters?['provider'];
          if (provider != null && provider != 'Any') {
            if (hotel.provider != provider) {
              return false;
            }
          }
          return true;
        }).toList();

    // Apply sorting
    final sortBy = _filters?['sortBy'];
    if (sortBy != null) {
      switch (sortBy) {
        case 'Price Low to High':
          filteredHotels.sort((a, b) => a.price.compareTo(b.price));
          break;
        case 'Price High to Low':
          filteredHotels.sort((a, b) => b.price.compareTo(a.price));
          break;
        case 'Rating High to Low':
          filteredHotels.sort((a, b) => b.rating.compareTo(a.rating));
          break;
      }
    }

    setState(() => _hotelResults = filteredHotels);
  }

  void _filterRentals() {
    if (!_filters!['types'].contains('Property')) {
      setState(() => _rentalResults = []);
      return;
    }

    var filteredRentals =
        _allRentals.where((rental) {
          // Search query filter
          if (_searchQuery.isNotEmpty) {
            final nameMatch = rental.name.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            );
            final addressMatch = rental.address.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            );
            if (!nameMatch && !addressMatch) {
              return false;
            }
          }

          // Price filter
          final minPrice =
              _filters?['minPrice'] != null &&
                      _filters!['minPrice'] != 'Minimum'
                  ? double.tryParse(_filters!['minPrice'])
                  : 0.0;
          final maxPrice =
              _filters?['maxPrice'] != null &&
                      _filters!['maxPrice'] != 'Maximum'
                  ? double.tryParse(_filters!['maxPrice'])
                  : double.infinity;
          if (rental.price < (minPrice ?? 0) ||
              rental.price > (maxPrice ?? double.infinity)) {
            return false;
          }

          // Provider filter
          final provider = _filters?['provider'];
          if (provider != null && provider != 'Any') {
            if (rental.provider != provider) {
              return false;
            }
          }

          return true;
        }).toList();

    // Apply sorting
    final sortBy = _filters?['sortBy'];
    if (sortBy != null) {
      switch (sortBy) {
        case 'Price Low to High':
          filteredRentals.sort((a, b) => a.price.compareTo(b.price));
          break;
        case 'Price High to Low':
          filteredRentals.sort((a, b) => b.price.compareTo(a.price));
          break;
        case 'Rating High to Low':
          filteredRentals.sort((a, b) => b.rating.compareTo(a.rating));
          break;
      }
    }

    setState(() => _rentalResults = filteredRentals);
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
                        onChanged: (value) {
                          _performSearch();
                        },
                        onSubmitted: (_) {
                          _performSearch();
                        },
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.tune, color: Colors.purple[400]),
                      onPressed: () async {
                        final result = await context.push<Map<String, dynamic>>(
                          '/filters',
                          extra: _filters,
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
                            if (_packageResults.isEmpty &&
                                _hotelResults.isEmpty &&
                                _rentalResults.isEmpty) ...[
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(32.0),
                                  child: Text(
                                    'No results found',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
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
