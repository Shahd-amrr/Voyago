import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../cards/suggestionCard.dart';
import '../models/package.dart';
import '../models/country.dart';
import '../models/city.dart';
import '../models/hotel.dart';
import '../database/supabase_service.dart';
import 'package:uuid/uuid.dart';

class SuggestionScreen extends StatefulWidget {
  final Map<String, dynamic> selections;
  const SuggestionScreen({super.key, required this.selections});

  @override
  State<SuggestionScreen> createState() => _SuggestionScreenState();
}

class _SuggestionScreenState extends State<SuggestionScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  Package? _similarPackage;
  bool _isLoading = true;
  String? _error;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _findSimilarPackage();
  }

  Future<void> _findSimilarPackage() async {
    try {
      if (widget.selections.isEmpty) {
        throw Exception('No selections provided');
      }

      final country = widget.selections['country'] as Country?;
      final city = widget.selections['city'] as City?;
      final hotel = widget.selections['hotel'] as Hotel?;
      final places = widget.selections['places'] as List<String>?;
      final fromDate = widget.selections['fromDate'] as DateTime?;
      final toDate = widget.selections['toDate'] as DateTime?;
      final tourismCompany = widget.selections['tourismCompany'] as String?;

      if (country == null ||
          city == null ||
          hotel == null ||
          places == null ||
          fromDate == null ||
          toDate == null) {
        throw Exception('Missing required selections');
      }

      final similarPackage = await _supabaseService.findSimilarPackage(
        cityId: city.cityID,
        hotelId: hotel.id,
        placeNames: places,
        fromDate: fromDate,
        toDate: toDate,
        provider: tourismCompany == 'Any' ? null : tourismCompany,
      );

      setState(() {
        _similarPackage = similarPackage;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error finding similar package: $e';
        _isLoading = false;
      });
      print('Error in _findSimilarPackage: $e');
    }
  }

  Future<void> _saveCustomizedPackage() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final city = widget.selections['city'] as City;
      final hotel = widget.selections['hotel'] as Hotel;
      final places = widget.selections['places'] as List<String>;
      final fromDate = widget.selections['fromDate'] as DateTime;
      final toDate = widget.selections['toDate'] as DateTime;

      await _supabaseService.saveCustomizedPackageRequest(
        cityId: city.cityID,
        hotelId: hotel.id,
        placeNames: places,
        fromDate: fromDate,
        toDate: toDate,
      );

      // Navigate to done screen
      String title = "New Trip Request Received!";
      String subTitle = "All Set! Someone will contact you shortly.";
      context.push('/done/$title/$subTitle');
    } catch (e) {
      print('Error saving customized package: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error saving package: $e')));
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with back button
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, size: 24),
                  ),
                  const Expanded(
                    child: Text(
                      'Similar Packages',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 24), // Balance the back button
                ],
              ),
              const SizedBox(height: 24),

              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_error != null)
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Go Back'),
                      ),
                    ],
                  ),
                )
              else if (_similarPackage == null) ...[
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: Text(
                            'No similar packages found',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _saveCustomizedPackage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple[500],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child:
                              _isSaving
                                  ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                  : const Text(
                                    'Continue to my own Trip',
                                    style: TextStyle(fontSize: 18),
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Most Similar Package heading
                const Text(
                  'Most Similar Package',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                SuggestionCard(
                  image: _similarPackage!.mainImage,
                  id: _similarPackage!.id,
                  title: _similarPackage!.name,
                  subTitle: _similarPackage!.description,
                ),

                const SizedBox(height: 16),

                // Custom trip button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveCustomizedPackage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple[500],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child:
                        _isSaving
                            ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                            : const Text(
                              'No I want my own Trip',
                              style: TextStyle(fontSize: 18),
                            ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
