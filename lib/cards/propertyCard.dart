import 'package:flutter/material.dart';
import '../theme.dart';
import '../models/RentalProperty.dart';
import 'package:url_launcher/url_launcher.dart';
import '../functions/chooseIcon.dart';

class PropertyCard extends StatelessWidget {
  final Property property;
  final Function()? onTap;

  const PropertyCard({super.key, required this.property, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.SmokyWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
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
                        property.mainImageUrl ?? '',
                        width: 120,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 120,
                            height: 100,
                            color: AppColors.Platinum,
                            child: const Icon(
                              Icons.image_not_supported,
                              color: AppColors.Fedora,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        return chooseIcon(
                          'star',
                          property.rating,
                          index: index,
                        );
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
                      property.title!,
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
                            chooseIcon('bed', property.bedrooms),
                            const SizedBox(width: 4),
                            Text('${property.bedrooms} Bedroom'),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            chooseIcon('people', property.sleeps),
                            const SizedBox(width: 4),
                            Text('Sleeps ${property.sleeps}'),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            chooseIcon('bathroom', property.bathrooms),
                            const SizedBox(width: 4),
                            Text('${property.bathrooms} Bathroom'),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final url =
                            'https://maps.google.com/?q=${property.location}';
                        if (await canLaunch(url)) {
                          await launch(url);
                        }
                      },
                      child: Row(
                        children: [
                          chooseIcon('location', property.location),
                          const SizedBox(width: 4),
                          Text(
                            'View on Maps',
                            style: TextStyle(
                              color: AppColors.Plum,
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
                        '${property.price!.toStringAsFixed(2)}\$',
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
  }
}
