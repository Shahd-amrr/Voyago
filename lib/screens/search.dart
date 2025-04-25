import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/package.dart';
import '../models/hotel.dart';
import '../models/RentalProperty.dart';
import '../database/dummyData.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isLoading = false;

  // Results
  List<Package> _packageResults = [];
  List<Hotel> _hotelResults = [];
  List<Property> _rentalResults = [];

  @override
  void initState() {
    super.initState();
    _searchController.text = 'California'; // Default search term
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
      _searchQuery = _searchController.text;
    });

    // In a real app, these would be actual search queries to your database
    // For now, we'll simulate search results
    _fetchPackages();
    _fetchHotels();
    _fetchRentals();
  }

  void _fetchPackages() async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 500));

      // In a real app, this would be a filtered query
      // For now, we'll use mock data
      setState(() {
        _packageResults = [DummyData.dummyPackages[0]];
      });
    } catch (e) {
      print('Error fetching packages: $e');
    }
  }

  void _fetchHotels() async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 700));

      // In a real app, this would be a filtered query
      setState(() {
        _hotelResults = [DummyData.dummyHotels[0]];
      });
    } catch (e) {
      print('Error fetching hotels: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _fetchRentals() async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 600));

      // In a real app, this would be a filtered query
      setState(() {
        _rentalResults = [DummyData.dummyProperties[0]];
      });
    } catch (e) {
      print('Error fetching rentals: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search input
            Padding(
              padding: const EdgeInsets.only(
                top: 22.0,
                //bottom: 0.0,
                right: 16,
                left: 16,
              ),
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
                      onPressed: () {
                        // Show filter options
                        context.push('/filters');
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Results
            Expanded(
              child:
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Packages section
                            if (_packageResults.isNotEmpty) ...[
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 16.0,
                                  top: 24.0,
                                  bottom: 8.0,
                                ),
                                child: Text(
                                  'Packages',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.purple[700],
                                  ),
                                ),
                              ),
                            ],

                            // Hotels section
                            if (_hotelResults.isNotEmpty) ...[
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 16.0,
                                  top: 24.0,
                                  bottom: 8.0,
                                ),
                                child: Text(
                                  'Hotels',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.purple[700],
                                  ),
                                ),
                              ),
                            ],

                            // Rentals section
                            if (_rentalResults.isNotEmpty) ...[
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 16.0,
                                  top: 24.0,
                                  bottom: 8.0,
                                ),
                                child: Text(
                                  'Rentals',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.purple[700],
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
}
