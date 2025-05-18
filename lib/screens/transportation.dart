import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/supabase_service.dart';
import '../models/country.dart';
import '../models/city.dart';
// Your theme colors here

class TransportationScreen extends StatefulWidget {
  const TransportationScreen({super.key});

  @override
  State<TransportationScreen> createState() => _TransportationScreenState();
}

class _TransportationScreenState extends State<TransportationScreen> {
  String selectedTrip = 'Round Trip';
  final SupabaseService _supabaseService = SupabaseService();
  final _prefs = SharedPreferences.getInstance();

  List<Country> _countries = [];
  List<City> _cities = [];
  List<String> _locationList = [];
  List<String> _destinationList = [];
  bool _isLoading = true;

  String? selectedLocation;
  String? selectedDestination;
  List<String> selectedTransport = [
    'Bus',
    'Train',
    'Flight',
  ]; // Initialize with all options selected

  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxPriceController = TextEditingController();
  final TextEditingController departureDateController = TextEditingController();
  final TextEditingController arrivalDateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  Future<void> _loadLocations() async {
    try {
      // Try to load from database first
      final countries = await _supabaseService.getCountries();
      final cities = await _supabaseService.getCities();

      final locationList = <String>[];
      final destinationList = <String>[];

      for (var country in countries) {
        final countryCities = cities.where(
          (city) => city.countryID == country.countryID,
        );
        for (var city in countryCities) {
          locationList.add('${country.countryName}, ${city.cityName}');
          destinationList.add('${country.countryName}, ${city.cityName}');
        }
      }

      // Save to SharedPreferences for future use
      final prefs = await _prefs;
      await prefs.setStringList('location_list', locationList);
      await prefs.setStringList('destination_list', destinationList);

      setState(() {
        _countries = countries;
        _cities = cities;
        _locationList = locationList;
        _destinationList = destinationList;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading locations from database: $e');
      // If database fails, try to load from SharedPreferences
      try {
        final prefs = await _prefs;
        final savedLocations = prefs.getStringList('location_list');
        final savedDestinations = prefs.getStringList('destination_list');

        if (savedLocations != null && savedDestinations != null) {
          setState(() {
            _locationList = savedLocations;
            _destinationList = savedDestinations;
            _isLoading = false;
          });
        } else {
          // If no saved data, use default locations
          setState(() {
            _locationList = [
              'Egypt, Cairo',
              'Turkey, Istanbul',
              'Saudi Arabia, Riyadh',
              'UAE, Dubai',
              'Jordan, Amman',
            ];
            _destinationList = [
              'Morocco, Casablanca',
              'Qatar, Doha',
              'Lebanon, Beirut',
              'France, Paris',
              'Spain, Madrid',
            ];
            _isLoading = false;
          });
        }
      } catch (e) {
        print('Error loading saved locations: $e');
        // If all fails, use default locations
        setState(() {
          _locationList = [
            'Egypt, Cairo',
            'Turkey, Istanbul',
            'Saudi Arabia, Riyadh',
            'UAE, Dubai',
            'Jordan, Amman',
          ];
          _destinationList = [
            'Morocco, Casablanca',
            'Qatar, Doha',
            'Lebanon, Beirut',
            'France, Paris',
            'Spain, Madrid',
          ];
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _selectDate(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      String formattedDate = DateFormat('dd/MM/yyyy').format(picked);
      controller.text = formattedDate;
    }
  }

  bool _isFormValid() {
    // Check if location and destination are different
    if (selectedLocation == selectedDestination) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location and destination cannot be the same'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    // Only location and destination are required
    if (selectedLocation == null || selectedDestination == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select location and destination'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    // If price is entered, validate it
    if (minPriceController.text.isNotEmpty ||
        maxPriceController.text.isNotEmpty) {
      if (!_isNumeric(minPriceController.text) ||
          !_isNumeric(maxPriceController.text)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter valid price values'),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }
    }

    // If dates are entered, validate them
    if (departureDateController.text.isNotEmpty) {
      if (selectedTrip == 'Round Trip' && arrivalDateController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select arrival date for round trip'),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }
    }

    return true;
  }

  bool _isNumeric(String value) {
    return double.tryParse(value) != null;
  }

  void _onNextPressed() {
    if (_isFormValid()) {
      // Extract city IDs from the selected location and destination
      final locationParts = selectedLocation!.split(', ');
      final destinationParts = selectedDestination!.split(', ');

      // Find the city IDs from the loaded cities
      final locationCity = _cities.firstWhere(
        (city) => city.cityName == locationParts[1],
        orElse: () => _cities.first,
      );

      final destinationCity = _cities.firstWhere(
        (city) => city.cityName == destinationParts[1],
        orElse: () => _cities.first,
      );

      // Parse dates if provided
      DateTime? departureDate;
      DateTime? arrivalDate;

      if (departureDateController.text.isNotEmpty) {
        departureDate = DateFormat(
          'dd/MM/yyyy',
        ).parse(departureDateController.text);
      }
      if (arrivalDateController.text.isNotEmpty) {
        arrivalDate = DateFormat(
          'dd/MM/yyyy',
        ).parse(arrivalDateController.text);
      }

      context.push(
        "/transportationResult",
        extra: {
          'selectedTransport': selectedTransport,
          'locationCityId': locationCity.cityID,
          'destinationCityId': destinationCity.cityID,
          'minPrice': minPriceController.text,
          'maxPrice': maxPriceController.text,
          'departureDate': departureDate,
          'arrivalDate': arrivalDate,
          'tripType': selectedTrip,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Trip Type Selector
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: const Color(0xffE0CFE0),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedTrip = 'One Way';
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color:
                                selectedTrip == 'One Way'
                                    ? const Color(0xffB57DB0)
                                    : Colors.transparent,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(15),
                              bottomLeft: Radius.circular(15),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'One Way',
                              style: TextStyle(
                                color:
                                    selectedTrip == 'One Way'
                                        ? Colors.white
                                        : Colors.black,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedTrip = 'Round Trip';
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color:
                                selectedTrip == 'Round Trip'
                                    ? const Color(0xffB57DB0)
                                    : Colors.transparent,
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(15),
                              bottomRight: Radius.circular(15),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'Round Trip',
                              style: TextStyle(
                                color:
                                    selectedTrip == 'Round Trip'
                                        ? Colors.white
                                        : Colors.black,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              const Text(
                'Location',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownSearch<String>(
                items: _locationList,
                selectedItem: selectedLocation,
                onChanged: (value) {
                  if (value == selectedDestination) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Location cannot be the same as destination',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  setState(() => selectedLocation = value);
                },
                dropdownDecoratorProps: DropDownDecoratorProps(
                  dropdownSearchDecoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey[300],
                    hintText: 'Select Location',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                popupProps: PopupProps.menu(
                  showSearchBox: true,
                  searchFieldProps: TextFieldProps(
                    decoration: InputDecoration(hintText: "Search location..."),
                  ),
                  itemBuilder:
                      (context, item, isSelected) =>
                          ListTile(title: Text(item)),
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Destination',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownSearch<String>(
                items: _destinationList,
                selectedItem: selectedDestination,
                onChanged: (value) {
                  if (value == selectedLocation) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Destination cannot be the same as location',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  setState(() => selectedDestination = value);
                },
                dropdownDecoratorProps: DropDownDecoratorProps(
                  dropdownSearchDecoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey[300],
                    hintText: 'Select Destination',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                popupProps: PopupProps.menu(
                  showSearchBox: true,
                  searchFieldProps: TextFieldProps(
                    decoration: InputDecoration(
                      hintText: "Search destination...",
                    ),
                  ),
                  itemBuilder:
                      (context, item, isSelected) =>
                          ListTile(title: Text(item)),
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Price (Optional)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: minPriceController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        hintText: 'Minimum',
                        fillColor: Colors.grey[300],
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: maxPriceController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        hintText: 'Maximum',
                        fillColor: Colors.grey[300],
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Dates
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Departure (Optional)",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: departureDateController,
                          readOnly: true,
                          onTap: () => _selectDate(departureDateController),
                          decoration: InputDecoration(
                            hintText: 'DD/MM/YYYY',
                            fillColor: Colors.grey[300],
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (selectedTrip == 'Round Trip')
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Arrival (Optional)",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: arrivalDateController,
                            readOnly: true,
                            onTap: () => _selectDate(arrivalDateController),
                            decoration: InputDecoration(
                              hintText: 'DD/MM/YYYY',
                              fillColor: Colors.grey[300],
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              const Text(
                "Transportation",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Column(
                children: [
                  CheckboxListTile(
                    title: const Text("Bus"),
                    value: selectedTransport.contains('Bus'),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          selectedTransport.add('Bus');
                        } else {
                          selectedTransport.remove('Bus');
                        }
                      });
                    },
                  ),
                  CheckboxListTile(
                    title: const Text("Train"),
                    value: selectedTransport.contains('Train'),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          selectedTransport.add('Train');
                        } else {
                          selectedTransport.remove('Train');
                        }
                      });
                    },
                  ),
                  CheckboxListTile(
                    title: const Text("Flight"),
                    value: selectedTransport.contains('Flight'),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          selectedTransport.add('Flight');
                        } else {
                          selectedTransport.remove('Flight');
                        }
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _onNextPressed,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: const Color(0xffB57DB0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'Next',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.normal,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
