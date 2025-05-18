import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  final SupabaseService _supabaseService = SupabaseService();
  final _prefs = SharedPreferences.getInstance();

  @override
  void initState() {
    super.initState();
    _fetchPrefs();
  }

  Future<void> _fetchPrefs() async {
    try {
      final isAuthenticated =
          Provider.of<AuthProvider>(context, listen: false).isAuthenticated;
      final prefs = await _prefs;

      if (isAuthenticated) {
        // Fetch from database for authenticated users
        final userId =
            Provider.of<AuthProvider>(context, listen: false).user?.userID;
        if (userId == null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('User not logged in')));
          return;
        }

        final userPrefs = await _supabaseService.getUserPreferences(userId);
        final countries = await _supabaseService.getCountries();
        final currencies = await _supabaseService.getCurrencies();

        final userCurrency = currencies.firstWhere(
          (c) => c.currencyID == userPrefs['CurrencyID'],
          orElse: () => currencies.first,
        );

        final userCountry = await _supabaseService.getCountryByCity(
          userPrefs['CityID'],
        );
        final cities = await _supabaseService.getCitiesByCountry(
          userCountry!.countryID,
        );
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
      } else {
        // Load from local storage for unauthenticated users
        final countries = await _supabaseService.getCountries();
        final currencies = await _supabaseService.getCurrencies();

        final savedCurrencyId = prefs.getString('currency_id');
        final savedCountryId = prefs.getString('country_id');
        final savedCityId = prefs.getString('city_id');
        final savedDarkTheme = prefs.getBool('dark_theme') ?? false;

        final userCurrency =
            savedCurrencyId != null
                ? currencies.firstWhere(
                  (c) => c.currencyID == savedCurrencyId,
                  orElse: () => currencies.first,
                )
                : currencies.first;

        Country? userCountry;
        City? userCity;
        List<City> cities = [];

        if (savedCountryId != null) {
          userCountry = countries.firstWhere(
            (c) => c.countryID == savedCountryId,
            orElse: () => countries.first,
          );
          cities = await _supabaseService.getCitiesByCountry(
            userCountry.countryID,
          );

          if (savedCityId != null) {
            userCity = cities.firstWhere(
              (c) => c.cityID == savedCityId,
              orElse: () => cities.first,
            );
          }
        }

        setState(() {
          _countries = countries;
          _cities = cities;
          _currencies = currencies;
          _selectedCurrency = userCurrency;
          _selectedCountry = userCountry;
          _selectedCity = userCity;
          _darkTheme = savedDarkTheme;
          _loading = false;
        });
      }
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
      final isAuthenticated =
          Provider.of<AuthProvider>(context, listen: false).isAuthenticated;
      final prefs = await _prefs;

      if (isAuthenticated) {
        // Update in database for authenticated users
        final userId =
            Provider.of<AuthProvider>(context, listen: false).user?.userID;
        if (userId == null) return;

        await _supabaseService.updateUserPreferences(
          userId: userId,
          currencyId: _selectedCurrency!.currencyID,
          cityId: _selectedCity!.cityID,
        );
      } else {
        // Save to local storage for unauthenticated users
        await prefs.setString('currency_id', _selectedCurrency!.currencyID);
        await prefs.setString('country_id', _selectedCountry!.countryID);
        await prefs.setString('city_id', _selectedCity!.cityID);
        await prefs.setBool('dark_theme', _darkTheme);
      }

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
                        onPressed: () => Navigator.pop(context, c),
                        child: Text(c.countryName),
                      ),
                    )
                    .toList(),
          ),
    );

    if (selected != null) {
      final cities = await _supabaseService.getCitiesByCountry(
        selected.countryID,
      );

      if (!mounted) return;

      if (cities.isNotEmpty) {
        final selectedCity = await showDialog<City>(
          context: context,
          builder:
              (context) => SimpleDialog(
                title: Text('Select City in ${selected.countryName}'),
                children:
                    cities
                        .map(
                          (city) => SimpleDialogOption(
                            onPressed: () => Navigator.pop(context, city),
                            child: Text(city.cityName),
                          ),
                        )
                        .toList(),
              ),
        );

        if (!mounted) return;

        if (selectedCity != null) {
          setState(() {
            _selectedCountry = selected;
            _selectedCity = selectedCity;
            _cities = cities;
          });
          _updateUserPreferences();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = Provider.of<AuthProvider>(context).isAuthenticated;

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
                      if (!isAuthenticated) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Dark Theme',
                              style: TextStyle(fontSize: 18),
                            ),
                            Switch(
                              value: _darkTheme,
                              onChanged: (value) {
                                setState(() {
                                  _darkTheme = value;
                                });
                                _updateUserPreferences();
                              },
                              activeColor: Colors.purple,
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                      ],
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
