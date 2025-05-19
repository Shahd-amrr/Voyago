import 'package:flutter/material.dart';
import 'package:voyago/theme.dart';
import 'package:go_router/go_router.dart';
import '../database/supabase_service.dart';

class FiltersScreen extends StatefulWidget {
  const FiltersScreen({super.key});

  @override
  State<FiltersScreen> createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<FiltersScreen> {
  // Price range controllers
  final TextEditingController _minPriceController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();

  // Travelers
  int _adults = 1;
  int _children = 0;

  // Selected types
  List<String> _availableTypes = [];
  List<String> _selectedTypes = [];

  // Sort options
  final List<String> _sortOptions = [
    'Price Low to High',
    'Price High to Low',
    'Rating High to Low',
    'Popularity',
    'Distance',
  ];
  String _selectedSortOption = 'Price Low to High';

  // Days options
  final List<String> _daysOptions = [
    'Any',
    '1-3 days',
    '4-7 days',
    '8-14 days',
    '15+ days',
  ];
  String _selectedDaysOption = 'Any';

  // Tourism companies
  List<String> _tourismCompanies = ['Any'];
  String _selectedTourismCompany = 'Any';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _minPriceController.text = 'Minimum';
    _maxPriceController.text = 'Maximum';
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final supabaseService = SupabaseService();

      // Load entity types
      _availableTypes = await supabaseService.getEntityTypes();
      _selectedTypes = List.from(_availableTypes); // Select all by default

      // Load tourism companies
      _tourismCompanies = [
        'Any',
        ...await supabaseService.getTourismCompanies(),
      ];

      setState(() => _isLoading = false);
    } catch (e) {
      print('Error loading filter data: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  void _toggleType(String type) {
    setState(() {
      if (_selectedTypes.contains(type)) {
        _selectedTypes.remove(type);
      } else {
        _selectedTypes.add(type);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.SmokyWhite,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, size: 24),
                  ),
                  const Expanded(
                    child: Text(
                      'Filters',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 24), // Balance the back button
                ],
              ),
            ),

            // Main content - scrollable
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Price range
                      const Text(
                        'Price',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          // Minimum price
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.Platinum,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: TextField(
                                controller: _minPriceController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  border: InputBorder.none,
                                ),
                                onTap: () {
                                  if (_minPriceController.text == 'Minimum') {
                                    _minPriceController.clear();
                                  }
                                },
                                onEditingComplete: () {
                                  if (_maxPriceController.text.isEmpty) {
                                    _minPriceController.text = 'Minimum';
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Maximum price
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.Platinum,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: TextField(
                                controller: _maxPriceController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  border: InputBorder.none,
                                ),
                                onTap: () {
                                  if (_maxPriceController.text == 'Maximum') {
                                    _maxPriceController.clear();
                                  }
                                },
                                onEditingComplete: () {
                                  if (_maxPriceController.text.isEmpty) {
                                    _maxPriceController.text = 'Maximum';
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Adults and Children
                      Row(
                        children: [
                          // Adults
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Adults',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: TextField(
                                    controller: TextEditingController(
                                      text: _adults.toString(),
                                    ),
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      border: InputBorder.none,
                                    ),
                                    onChanged: (value) {
                                      if (value.isNotEmpty) {
                                        setState(() {
                                          _adults = int.tryParse(value) ?? 1;
                                          if (_adults < 1) {
                                            _adults = 1;
                                          }
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Children
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Childs',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: TextField(
                                    controller: TextEditingController(
                                      text: _children.toString(),
                                    ),
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      border: InputBorder.none,
                                    ),
                                    onChanged: (value) {
                                      if (value.isNotEmpty) {
                                        setState(() {
                                          _children = int.tryParse(value) ?? 0;
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Days dropdown
                      const Text(
                        'Days',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildDropdown(_daysOptions, _selectedDaysOption, (
                        value,
                      ) {
                        setState(() {
                          _selectedDaysOption = value!;
                        });
                      }),
                      const SizedBox(height: 24),

                      // Sort By dropdown
                      const Text(
                        'Sort By',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildDropdown(_sortOptions, _selectedSortOption, (
                        value,
                      ) {
                        setState(() {
                          _selectedSortOption = value!;
                        });
                      }),
                      const SizedBox(height: 24),

                      // Type dropdown and chips
                      const Text(
                        'Type',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildDropdown(_availableTypes, null, (value) {
                        if (value != null && !_selectedTypes.contains(value)) {
                          setState(() {
                            _selectedTypes.add(value);
                          });
                        }
                      }),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            _selectedTypes.map((type) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(type),
                                    const SizedBox(width: 4),
                                    GestureDetector(
                                      onTap: () => _toggleType(type),
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: BoxDecoration(
                                          color: Colors.purple[400],
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                      ),
                      const SizedBox(height: 24),

                      // Tourism Company dropdown
                      const Text(
                        'Tourism Company',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildDropdown(
                        _tourismCompanies,
                        _selectedTourismCompany,
                        (value) {
                          setState(() {
                            _selectedTourismCompany = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),

            // Apply button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Apply filters and return to search screen
                    context.pop({
                      'minPrice':
                          _minPriceController.text == 'Minimum'
                              ? "0"
                              : _minPriceController.text,
                      'maxPrice':
                          _maxPriceController.text == 'Maximum'
                              ? double.infinity.toString()
                              : _maxPriceController.text,
                      'adults': _adults,
                      'children': _children,
                      'days':
                          _selectedDaysOption == 'Any'
                              ? null
                              : _selectedDaysOption,
                      'sortBy': _selectedSortOption,
                      'types': _selectedTypes,
                      'tourismCompany':
                          _selectedTourismCompany == 'Any'
                              ? null
                              : _selectedTourismCompany,
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple[500],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text('Apply', style: TextStyle(fontSize: 18)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to build dropdown fields
  Widget _buildDropdown(
    List<String> options,
    String? selectedValue,
    Function(String?) onChanged,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedValue,
          hint: const Text('Select'),
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down),
          items:
              options.map((String option) {
                return DropdownMenuItem<String>(
                  value: option,
                  child: Text(option),
                );
              }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
