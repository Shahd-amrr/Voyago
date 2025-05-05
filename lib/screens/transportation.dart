import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
// Your theme colors here

class TransportationScreen extends StatefulWidget {
  const TransportationScreen({super.key});

  @override
  State<TransportationScreen> createState() => _TransportationScreenState();
}

class _TransportationScreenState extends State<TransportationScreen> {
  String selectedTrip = 'Round Trip';

  final List<String> locationList = [
    'Egypt, Cairo',
    'Turkey, Istanbul',
    'Saudi Arabia, Riyadh',
    'UAE, Dubai',
    'Jordan, Amman',
  ];

  final List<String> destinationList = [
    'Morocco, Casablanca',
    'Qatar, Doha',
    'Lebanon, Beirut',
    'France, Paris',
    'Spain, Madrid',
  ];

  String? selectedLocation;
  String? selectedDestination;
  String? selectedPassengers = '1';
  List<String> selectedTransport = [];

  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxPriceController = TextEditingController();
  final TextEditingController departureDateController = TextEditingController();
  final TextEditingController arrivalDateController = TextEditingController();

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
    return selectedLocation != null &&
        selectedDestination != null &&
        minPriceController.text.isNotEmpty &&
        maxPriceController.text.isNotEmpty &&
        departureDateController.text.isNotEmpty &&
        (selectedTrip == 'One Way' || arrivalDateController.text.isNotEmpty) &&
        selectedPassengers != null &&
        selectedTransport.isNotEmpty &&
        _isNumeric(minPriceController.text) &&
        _isNumeric(maxPriceController.text);
  }

  bool _isNumeric(String value) {
    return double.tryParse(value) != null;
  }

  void _onNextPressed() {
    if (_isFormValid()) {
      context.push("/transportationResult", extra: selectedTransport);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(' please fill empty feilds '),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                items: locationList,
                selectedItem: selectedLocation,
                onChanged: (value) => setState(() => selectedLocation = value),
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
                items: destinationList,
                selectedItem: selectedDestination,
                onChanged:
                    (value) => setState(() => selectedDestination = value),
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
                'Price',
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
                          "Departure",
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
                            "Arrival",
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
                "Passenger",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownSearch<String>(
                items: List.generate(10, (index) => (index + 1).toString()),
                selectedItem: selectedPassengers,
                onChanged:
                    (value) => setState(() => selectedPassengers = value),
                dropdownDecoratorProps: DropDownDecoratorProps(
                  dropdownSearchDecoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey[300],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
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
