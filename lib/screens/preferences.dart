import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/supabase_service.dart';
import '../database/auth_provider.dart';
import '../models/country.dart';
import '../models/currency.dart';
import '../models/city.dart';

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  bool _darkTheme = false;
  Country? _selectedCountry;
  City? _selectedCity;
  Currency? _selectedCurrency;
  List<Country> _countries = [];
  List<City> _cities = [];
  List<Currency> _currencies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchPrefs();
  }

  Future<void> _fetchPrefs() async {
    try {
      final userId =
          Provider.of<AuthProvider>(context, listen: false).user?.userID;
      if (userId == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('User not logged in')));
        return;
      }

      final service = SupabaseService();

      // Fetch user preferences
      final userPrefs = await service.getUserPreferences(userId);

      // Fetch available options
      final countries = await service.getCountries();
      final currencies = await service.getCurrencies();

      // Find the user's selected currency and country
      final userCurrency = currencies.firstWhere(
        (c) => c.currencyID == userPrefs['CurrencyID'],
        orElse: () => currencies.first,
      );

      final userCountry = await service.getCountryByCity(userPrefs['CityID']);

      // Fetch cities for the selected country
      final cities = await service.getCitiesByCountry(userCountry!.countryID);

      // Find the user's selected city
      final userCity = cities.firstWhere(
        (c) => c.cityID == userPrefs['CityID'],
        orElse: () => cities.first,
      );

      setState(() {
        _countries = countries;
        _cities = cities;
        _currencies = currencies;
        _selectedCurrency = userCurrency;
        _selectedCountry = userCountry;
        _selectedCity = userCity;
        _loading = false;
      });
    } catch (e) {
      print('Error loading preferences: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading preferences: $e')));
      setState(() => _loading = false);
    }
  }

  Future<void> _updateUserPreferences() async {
    try {
      final userId =
          Provider.of<AuthProvider>(context, listen: false).user?.userID;
      if (userId == null) return;

      final service = SupabaseService();
      await service.updateUserPreferences(
        userId: userId,
        currencyId: _selectedCurrency!.currencyID,
        cityId: _selectedCity!.cityID,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preferences updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('Error updating preferences: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating preferences: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _selectCountry() async {
    final selected = await showDialog<Country>(
      context: context,
      builder:
          (context) => SimpleDialog(
            title: const Text('Select Location'),
            children:
                _countries
                    .map(
                      (c) => SimpleDialogOption(
                        onPressed: () async {
                          Navigator.pop(context, c);
                          // After selecting country, show city selection
                          final service = SupabaseService();
                          final cities = await service.getCitiesByCountry(
                            c.countryID,
                          );
                          if (cities.isNotEmpty) {
                            final selectedCity = await showDialog<City>(
                              context: context,
                              builder:
                                  (context) => SimpleDialog(
                                    title: Text(
                                      'Select City in ${c.countryName}',
                                    ),
                                    children:
                                        cities
                                            .map(
                                              (city) => SimpleDialogOption(
                                                onPressed:
                                                    () => Navigator.pop(
                                                      context,
                                                      city,
                                                    ),
                                                child: Text(city.cityName),
                                              ),
                                            )
                                            .toList(),
                                  ),
                            );
                            if (selectedCity != null) {
                              setState(() {
                                _selectedCountry = c;
                                _selectedCity = selectedCity;
                                _cities = cities;
                              });
                              _updateUserPreferences();
                            }
                          }
                        },
                        child: Text(c.countryName),
                      ),
                    )
                    .toList(),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: Colors.black),
        title: const Text(
          'Preferences',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 32,
          ),
        ),
        centerTitle: true,
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Dark Theme',
                            style: TextStyle(fontSize: 18),
                          ),
                          Switch(
                            value: _darkTheme,
                            activeColor: Colors.purple,
                            onChanged: (val) {
                              setState(() {
                                _darkTheme = val;
                                // TODO: Apply theme change in your app
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Currency',
                            style: TextStyle(fontSize: 18),
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () async {
                              final selected = await showDialog<Currency>(
                                context: context,
                                builder:
                                    (context) => SimpleDialog(
                                      title: const Text('Select Currency'),
                                      children:
                                          _currencies
                                              .map(
                                                (c) => SimpleDialogOption(
                                                  onPressed:
                                                      () => Navigator.pop(
                                                        context,
                                                        c,
                                                      ),
                                                  child: Text(
                                                    '${c.currencySymbol}  ${c.currencyName}',
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                    ),
                              );
                              if (selected != null) {
                                setState(() => _selectedCurrency = selected);
                                _updateUserPreferences();
                              }
                            },
                            child: Text(
                              _selectedCurrency?.currencySymbol ?? '',
                              style: const TextStyle(
                                fontSize: 32,
                                color: Colors.purple,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('City', style: TextStyle(fontSize: 18)),
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: _selectCountry,
                            child: Text(
                              _selectedCountry == null || _selectedCity == null
                                  ? 'Select Location'
                                  : '${_selectedCountry?.countryName}, ${_selectedCity?.cityName}',
                              style: TextStyle(
                                fontSize: 18,
                                color:
                                    _selectedCountry == null
                                        ? Colors.grey
                                        : Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
    );
  }
}
