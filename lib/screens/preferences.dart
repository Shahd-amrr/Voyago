import 'package:flutter/material.dart';
import '../database/supabase_service.dart';
import '../models/country.dart';
import '../models/currency.dart';

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  bool _darkTheme = false;
  Country? _selectedCountry;
  Currency? _selectedCurrency;
  List<Country> _countries = [];
  List<Currency> _currencies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchPrefs();
  }

  Future<void> _fetchPrefs() async {
    final service = SupabaseService();
    final countries = await service.getCountries();
    final currencies = await service.getCurrencies();
    setState(() {
      _countries = countries;
      _currencies = currencies;
      // Set defaults or load from user profile/settings
      _selectedCountry = countries.isNotEmpty ? countries.first : null;
      _selectedCurrency = currencies.isNotEmpty ? currencies.first : null;
      _loading = false;
    });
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
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Dark Theme', style: TextStyle(fontSize: 18)),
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
                        const Text('Currency', style: TextStyle(fontSize: 18)),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () async {
                            final selected = await showDialog<Currency>(
                              context: context,
                              builder: (context) => SimpleDialog(
                                title: const Text('Select Currency'),
                                children: _currencies
                                    .map((c) => SimpleDialogOption(
                                          onPressed: () => Navigator.pop(context, c),
                                          child: Text('${c.symbol}  ${c.name}'),
                                        ))
                                    .toList(),
                              ),
                            );
                            if (selected != null) {
                              setState(() => _selectedCurrency = selected);
                            }
                          },
                          child: Text(
                            _selectedCurrency?.symbol ?? '',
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
                        const Text('Country', style: TextStyle(fontSize: 18)),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () async {
                            final selected = await showDialog<Country>(
                              context: context,
                              builder: (context) => SimpleDialog(
                                title: const Text('Select Country'),
                                children: _countries
                                    .map((c) => SimpleDialogOption(
                                          onPressed: () => Navigator.pop(context, c),
                                          child: Text(c.name),
                                        ))
                                    .toList(),
                              ),
                            );
                            if (selected != null) {
                              setState(() => _selectedCountry = selected);
                            }
                          },
                          child: Text(
                            _selectedCountry?.name ?? '',
                            style: const TextStyle(fontSize: 18),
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
