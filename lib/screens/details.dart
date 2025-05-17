import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:voyago/cards/hotelCard.dart';
import 'package:voyago/cards/propertyCard.dart';
import 'package:provider/provider.dart';
import '../database/auth_provider.dart';
import '../models/detailItem.dart'; // <-- Use the generic interface
import '../models/package.dart';
import '../models/review.dart';
import '../models/hotel.dart';
import '../models/RentalProperty.dart';
import '../cards/packageCard.dart';
import '../cards/reviewCard.dart';
import '../theme.dart';
import '../database/dummyData.dart';

class DetailScreen extends StatefulWidget {
  final String itemID;
  final String type;
  final item;

  DetailScreen({super.key, required this.itemID, required this.type})
    : item = _findItem(itemID, type);

  // Static method to find the item
  static DetailItem? _findItem(String id, String type) {
    try {
      if (type == "Package") {
        return DummyData.dummyPackages.firstWhere(
          (package) => package.id == id,
        );
      } else if (type == "Hotel") {
        return DummyData.dummyHotels.firstWhere((hotel) => hotel.id == id);
      } else if (type == "Property") {
        return DummyData.dummyProperties.firstWhere(
          (property) => property.id == id,
        );
      }
      return null; // Return null if no item is found
    } catch (e) {
      return null;
    }
  }

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  final List<String> _selectedImages = [];
  // Add to your state class
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _submitComment() {
    if (_commentController.text.isEmpty) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final newReview = Review(
      reviewID: "1",
      entityID: widget.itemID,
      userID: authProvider.user?.userID ?? '',
      rating: 5,
      reviewText: _commentController.text,
      imagesUrl: _selectedImages,
      date: DateTime.now(),
    );

    setState(() {
      widget.item?.addReview(newReview);
      _commentController.clear();
      _selectedImages.clear();
    });
  }

  Future<void> _pickImage() async {
    try {
      final List<XFile> pickedFiles = await _imagePicker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
        requestFullMetadata: false,
      );

      if (pickedFiles.isNotEmpty) {
        setState(() {
          _selectedImages.addAll(pickedFiles.map((file) => file.path));
        });
      }
    } catch (e) {
      print(
        'Error picking images: $e', // Show error message to user
      ); // Show error message to user

      // Show error message to user
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to pick images')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.item == null) {
      return _buildErrorScreen(context);
    }

    final item = widget.item!;

    return Scaffold(
      backgroundColor: AppColors.SmokyWhite,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero packageData image and header section
                  _buildHeroSection(item),
                  SizedBox(height: 10),

                  // Destination and agency info
                  _buildInfoSection(item),
                  SizedBox(height: 10),

                  // Book Now button
                  _buildBookButton(item),
                  SizedBox(height: 10),

                  // Details section
                  _buildDetailsSection(item),
                  SizedBox(height: 10),

                  // Details section
                  if (item is Hotel || item is Property)
                    _buildAmenitiesSection(item),
                  if (item is Hotel || item is Property) SizedBox(height: 10),

                  // Preview section
                  _buildPreviewSection(item),
                  SizedBox(height: 10),

                  // Other Prices section
                  _buildOtherPricesSection(DummyData.dummyPackages),
                  SizedBox(height: 10),

                  // Reviews section
                  _buildReviewsSection(item),
                  SizedBox(height: 10),

                  // Bottom Book Now button
                  _buildBookButton(item),
                  SizedBox(height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection(DetailItem item) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(16),
          ),
          child: Image.network(
            item.mainImage,
            height: 250,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 250,
                width: double.infinity,
                color: AppColors.Platinum,
                child: const Icon(Icons.image, color: AppColors.Fedora),
              );
            },
          ),
        ),
        Positioned(
          top: 16,
          left: 16,
          child: Text(
            'Offer',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [
                Shadow(
                  offset: const Offset(0, 1),
                  blurRadius: 3.0,
                  color: Colors.black.withOpacity(0.5),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 24),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection(DetailItem item) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.provider,
                  style: TextStyle(fontSize: 16, color: AppColors.Fedora),
                ),
              ],
            ),
          ),
          Row(
            children: [
              _buildIconButton(Icons.cloud, () {
                // Add cloud-related logic
              }),
              const SizedBox(width: 8),
              _buildIconButton(Icons.location_on, () {
                // Add location-related logic
              }),
              const SizedBox(width: 8),
              // _buildIconButton(
              //   item.isFavorite ? Icons.favorite : Icons.favorite_border,
              //   () {
              //     setState(() {
              //       item.isFavorite = !item.isFavorite;
              //     });
              //   },
              // ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, color: AppColors.Plum),
      ),
    );
  }

  Widget _buildBookButton(DetailItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: ElevatedButton(
        onPressed: () {
          /* Booking logic */
          context.push('/booking/${item.id}/${item.runtimeType}');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.Plum,
          foregroundColor: AppColors.SmokyWhite,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: const Text('Book Now', style: TextStyle(fontSize: 18)),
      ),
    );
  }

  Widget _buildDetailsSection(DetailItem item) {
    bool isExpanded = false;

    return StatefulBuilder(
      builder: (context, setState) {
        return GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              builder: (BuildContext context) {
                return DraggableScrollableSheet(
                  initialChildSize: 0.5,
                  minChildSize: 0.3,
                  maxChildSize: 0.9,
                  expand: false,
                  builder: (context, scrollController) {
                    return SingleChildScrollView(
                      controller: scrollController,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Details',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.Plum,
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.close),
                                  onPressed: () => context.pop(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              item.description,
                              style: const TextStyle(fontSize: 16, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Details',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.Plum,
                        ),
                      ),
                      Text(
                        'See more',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.description,
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAmenitiesSection(DetailItem item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Amenities',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.Plum,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children:
                  item.amenities.map((a) => Chip(label: Text(a))).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewSection(DetailItem item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Preview',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.Plum,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100, // Fixed height for the ListView
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: item.imagesUrl.length,
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      item.imagesUrl[index],
                      height: 100,
                      width: 100, // Set a fixed width for consistent sizing
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 100,
                          width: 100,
                          color: AppColors.Platinum,
                          child: const Icon(
                            Icons.image,
                            color: AppColors.Fedora,
                          ),
                        );
                      },
                    ),
                  );
                },
                separatorBuilder: (context, index) => const SizedBox(width: 8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtherPricesSection(List<DetailItem> items) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Other Prices',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.Plum,
              ),
            ),
            ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 16),
              physics: const NeverScrollableScrollPhysics(),
              separatorBuilder:
                  (context, index) => const SizedBox(height: 16), // spacing
              itemCount: items.length,
              itemBuilder: (context, index) {
                if (items[0] is Package) {
                  return PackageCard(
                    id: items[index].id,
                    image: items[index].mainImage,
                    title: (items[index] as Package).middle,
                    top: (items[index] as Package).top,
                    buttom: (items[index] as Package).buttom,
                    onTap: () {
                      context.push('/details/${items[index].id}');
                    },
                  );
                } else if (items[0] is Hotel) {
                  return HotelCard(
                    id: items[index].id,
                    image: items[index].mainImage,
                    title: items[index].name,
                    subTitle: items[index].address,
                    rating: items[index].rating,
                    onTap: () {
                      context.push('/details/${items[index].id}');
                    },
                  );
                } else if (items[0] is Property) {
                  return PropertyCard(
                    id: items[index].id,
                    mainImage: items[index].mainImage,
                    name: items[index].name,
                    locationLink: (items[index] as Property).locationLink,
                    price: items[index].price,
                    bathrooms: (items[index] as Property).bathrooms,
                    bedrooms: (items[index] as Property).bedrooms,
                    sleeps: (items[index] as Property).sleeps,
                    rating: items[index].rating,
                    onTap: () {
                      context.push('/details/${items[index].id}');
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsSection(DetailItem item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reviews',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.Plum,
              ),
            ),
            const SizedBox(height: 12),
            _buildCommentInput(),
            const SizedBox(height: 16),
            _buildReviewsList(item),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentInput() {
    return Column(
      children: [
        Row(
          children: [
            // User Avatar
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(
                  'https://example.com/current_user_avatar.jpg', // Replace with actual user avatar
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        decoration: const InputDecoration(
                          hintText: 'Add a comment...',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        maxLines: null,
                        keyboardType: TextInputType.multiline,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(Icons.image, color: Colors.grey[400]),
                      onPressed: _pickImage,
                    ),
                    IconButton(
                      icon: Icon(Icons.send, color: Colors.blue),
                      onPressed: _submitComment,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
        if (_selectedImages.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _selectedImages.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder:
                    (context, index) => Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            _selectedImages[index],
                            width: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _removeImage(index),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildReviewsList(DetailItem item) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sortedReviews = List<Review>.from(item.reviews)
          ..sort((a, b) => b.date.compareTo(a.date));
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: sortedReviews.length > 3 ? 400 : double.infinity,
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const ClampingScrollPhysics(),
            itemCount: sortedReviews.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              return ReviewCard(review: sortedReviews[index]);
            },
          ),
        );
      },
    );
  }

  Widget _buildErrorScreen(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Item not available\nPlease try again later',
              style: TextStyle(fontSize: 18, color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}
