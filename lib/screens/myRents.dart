import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/supabase_service.dart';
import '../models/currency.dart';
import '../models/rentalProperty.dart';
import '../database/auth_provider.dart';
import 'package:voyago/theme.dart';


class MyRentsScreen extends StatefulWidget {
  const MyRentsScreen({super.key});

  @override
  State<MyRentsScreen> createState() => _MyRentsScreenState();
}

class _MyRentsScreenState extends State<MyRentsScreen> {
  List<Property> _rents = [];
  bool _loading = true;
  Currency? _userCurrency;
  final supabaseService = SupabaseService();

  @override
  void initState() {
    super.initState();
    _fetchRents();
    _loadCurrency();
  }

  Future<void> _loadCurrency() async {
    _userCurrency = await _getCurrency(context);
    setState(() {});
  }

  Future<Currency?> _getCurrency(BuildContext context) async {
    final supabaseService = SupabaseService();
    final userId =
        Provider.of<AuthProvider>(context, listen: false).user?.userID;

    final prefs = await SharedPreferences.getInstance();

    if (userId != null) {
      return await supabaseService.getUserCurrency(userId);
    } else {
      final currencies = await supabaseService.getCurrencies();
      return currencies.firstWhere(
        (c) => c.currencyID == prefs.getString('CurrencyID'),
        orElse: () => currencies.first,
      );
    }
  }

  Future<void> _fetchRents() async {
    try {
      final userId =
          Provider.of<AuthProvider>(context, listen: false).user?.userID;
      if (userId == null) {
        setState(() {
          _loading = false;
        });
        return;
      }
      final rents = await supabaseService.getUserRents(userId);

      setState(() {
        _rents = rents;
        _loading = false;
      });
    } catch (e) {
      print('Error fetching rents: $e');
      setState(() {
        _loading = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading rents: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:AppColors.smokyWhite,
      appBar: AppBar(
        backgroundColor:AppColors.smokyWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 28),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'My Rents',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
        centerTitle: true,
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: _rents.length,
                        itemBuilder: (context, index) {
                          final rent = _rents[index];
                          return _RentCard(
                            property: rent,
                            userCurrency: _userCurrency,
                            supabaseService: supabaseService,
                            onDelete: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder:
                                    (context) => AlertDialog(
                                      title: const Text('Delete Rent'),
                                      content: const Text(
                                        'Are you sure you want to delete this rent?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => context.pop(false),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () => {context.pop(true)},
                                          child: const Text(
                                            'Delete',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ),
                                      ],
                                    ),
                              );
                              if (confirm == true) {
                                await SupabaseService().deleteProperty(rent.id);
                                setState(() {
                                  _rents.removeAt(index);
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Rent deleted successfully'),
                                  ),
                                );
                              }
                            },
                            onEdit: () async {
                              final shouldRefresh = await context.push<bool>('/addRent', extra: rent);
                              if (shouldRefresh == true) {
                                _fetchRents();
                              }
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:AppColors.plum,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () async {
                          final shouldRefresh = await context.push<bool>('/addRent');
                          if (shouldRefresh == true) {
                            _fetchRents();
                          }
                        },
                        child: const Text(
                          'Add Rent',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.smokyWhite,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
    );
  }
}

class _RentCard extends StatelessWidget {
  final Property property;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final Currency? userCurrency;
  final SupabaseService supabaseService;

  const _RentCard({
    required this.property,
    required this.onDelete,
    required this.onEdit,
    required this.userCurrency,
    required this.supabaseService,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = property.mainImage.isNotEmpty ? property.mainImage : "";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl,
                  width: 120,
                  height: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.image, color:AppColors.fedora),
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.codGray,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.bed_outlined,
                          size: 16,
                          color: AppColors.fedora,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${property.bedrooms} Bedroom',
                            style: const TextStyle(
                              color: AppColors.fedora,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.people_outline,
                          size: 16,
                          color: AppColors.fedora,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Sleeps ${property.sleeps}',
                            style: const TextStyle(
                              color: AppColors.fedora,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.shower_outlined,
                          size: 16,
                          color: AppColors.fedora,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${property.bathrooms} Bathroom',
                            style: const TextStyle(
                              color: AppColors.fedora,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${NumberFormat.decimalPattern().format(supabaseService.convertPrice(property.price, userCurrency?.currencyCode ?? ''))} ${userCurrency?.currencySymbol ?? "E"}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.codGray,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.plum,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.white,
                    size: 18,
                  ),
                  label: const Text(
                    'Delete',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.plum,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: Colors.white,
                    size: 18,
                  ),
                  label: const Text(
                    'Edit',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
