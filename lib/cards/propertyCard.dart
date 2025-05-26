import 'package:flutter/material.dart';
import '../theme.dart';
import 'package:url_launcher/url_launcher.dart';
import '../functions/chooseIcon.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/currency.dart';
import '../database/supabase_service.dart';
import '../database/auth_provider.dart';

class PropertyCard extends StatelessWidget {
  final String id;
  final String mainImage;
  final String locationLink;
  final double rating;
  final String name;
  final int bedrooms;
  final int sleeps;
  final int bathrooms;
  final double price;
  final Function()? onTap;

  const PropertyCard({
    super.key,
    required this.id,
    this.mainImage = "",
    this.locationLink = "",
    this.rating = 0,
    this.name = "",
    this.bedrooms = 0,
    this.bathrooms = 0,
    this.sleeps = 0,
    this.price = 0,
    this.onTap,
  });

  Future<Currency?> _getCurrency(BuildContext context) async {
    // Capture all context-dependent values before any async operations
    final supabaseService = SupabaseService();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.user?.userID;

    // Now perform async operations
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

  @override
  Widget build(BuildContext context) {
    final supabaseService = SupabaseService();

    return FutureBuilder<Currency?>(
      future: _getCurrency(context),
      builder: (context, snapshot) {
        final userCurrency = snapshot.data;

        return GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.smokyWhite,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(25),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image + Stars
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            mainImage,
                            width: 120,
                            height: 100,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 120,
                                height: 100,
                                color: AppColors.platinum,
                                child: const Icon(
                                  Icons.image_not_supported,
                                  color: AppColors.fedora,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(5, (index) {
                            return chooseIcon('star', rating, index: index);
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Property Details + Price
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                chooseIcon('bed', bedrooms),
                                const SizedBox(width: 4),
                                Text('$bedrooms Bedroom'),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                chooseIcon('people', sleeps),
                                const SizedBox(width: 4),
                                Text('Sleeps $sleeps'),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                chooseIcon('bathroom', bathrooms),
                                const SizedBox(width: 4),
                                Text('$bathrooms Bathroom'),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () async {
                            if (await canLaunchUrl(Uri.parse(locationLink))) {
                              await launchUrl(Uri.parse(locationLink));
                            }
                          },
                          child: Row(
                            children: [
                              chooseIcon('location', locationLink),
                              const SizedBox(width: 4),
                              Text(
                                'View on Maps',
                                style: TextStyle(
                                  color: AppColors.plum,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '${supabaseService.convertPrice(price, userCurrency?.currencyCode ?? '')} ${userCurrency?.currencySymbol ?? "E"}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
