import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:voyago/cards/hotelCard.dart';
import 'package:voyago/cards/propertyCard.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/auth_provider.dart';
import '../functions/chooseIcon.dart';
import '../models/detailItem.dart';
import '../models/package.dart';
import '../models/review.dart';
import '../models/hotel.dart';
import '../models/rentalProperty.dart';
import '../models/user.dart';
import '../cards/packageCard.dart';
import '../cards/reviewCard.dart';
import '../theme.dart';
import '../database/supabase_service.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';

class DetailScreenNotifier extends ChangeNotifier {
  String? _currentId;
  String? _currentType;

  String? get currentId => _currentId;
  String? get currentType => _currentType;

  void updateDetails(String id, String type) {
    _currentId = id;
    _currentType = type;
    notifyListeners();
  }
}

class DetailScreen extends StatefulWidget {
  final String itemID;
  final String type;

  const DetailScreen({super.key, required this.itemID, required this.type});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  final List<String> _selectedImages = [];
  final ImagePicker _imagePicker = ImagePicker();
  bool _isLoading = true;
  DetailItem? _item;
  List<DetailItem> _similarItems = [];
  bool _isFavorite = false;
  int _rating = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _loadItemDetails();
    _checkFavoriteStatus();
    _isInitialized = true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final notifier = Provider.of<DetailScreenNotifier>(context);
    final String? currentId = notifier.currentId;
    final String? currentType = notifier.currentType;

    // Only run after initial setup
    // If ID or type changed, reload data
    if (_isInitialized &&
        (currentId != widget.itemID || currentType != widget.type)) {
      _loadItemDetails();
      _checkFavoriteStatus();
      notifier.updateDetails(widget.itemID, widget.type); // optional
    }
  }

  @override
  void didUpdateWidget(covariant DetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.itemID != widget.itemID || oldWidget.type != widget.type) {
      _loadItemDetails();
      _checkFavoriteStatus();
    }
  }

  Future<void> _loadItemDetails() async {
    setState(() => _isLoading = true);
    try {
      final supabaseService = SupabaseService();
      DetailItem? item;
      List<DetailItem> similarItems = [];

      switch (widget.type) {
        case 'Package':
          item = await supabaseService.getPackage(widget.itemID);
          similarItems = await supabaseService.getSimilarPackages(
            widget.itemID,
            item.name,
          );
          break;
        case 'Hotel':
          item = await supabaseService.getHotel(widget.itemID);
          similarItems = await supabaseService.getSimilarHotels(
            widget.itemID,
            item.name,
          );
          break;
        case 'Property':
          item = await supabaseService.getProperty(widget.itemID);
          similarItems = await supabaseService.getSimilarProperties(
            widget.itemID,
            item.name,
          );
          break;
      }

      if (mounted) {
        setState(() {
          _item = item;
          _similarItems = similarItems;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading item details: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _checkFavoriteStatus() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final prefs = await SharedPreferences.getInstance();

    // Get saved items from local storage
    final savedPackages = prefs.getStringList('saved_packages') ?? [];
    final savedHotels = prefs.getStringList('saved_hotel') ?? [];
    final savedRentals = prefs.getStringList('saved_rentals') ?? [];

    // Check if item is saved locally
    bool isSavedLocally = false;
    switch (widget.type) {
      case 'Package':
        isSavedLocally = savedPackages.contains(widget.itemID);
        break;
      case 'Hotel':
        isSavedLocally = savedHotels.contains(widget.itemID);
        break;
      case 'Property':
        isSavedLocally = savedRentals.contains(widget.itemID);
        break;
    }

    setState(() {
      _isFavorite = isSavedLocally;
    });

    // If authenticated, check database
    if (authProvider.isAuthenticated) {
      try {
        final isSaved = await SupabaseService().isItemSaved(
          authProvider.user!.userID,
          widget.itemID,
        );
        setState(() {
          _isFavorite = isSaved;
        });
      } catch (e) {
        print('Error checking favorite status: $e');
      }
    }
  }

  Future<void> _toggleFavorite() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final prefs = await SharedPreferences.getInstance();

    // Get current saved items
    final savedPackages = prefs.getStringList('saved_packages') ?? [];
    final savedHotels = prefs.getStringList('saved_hotel') ?? [];
    final savedRentals = prefs.getStringList('saved_rentals') ?? [];

    setState(() {
      _isFavorite = !_isFavorite;
    });

    if (_isFavorite) {
      // Save locally
      switch (widget.type) {
        case 'Package':
          savedPackages.add(widget.itemID);
          await prefs.setStringList('saved_packages', savedPackages);
          break;
        case 'Hotel':
          savedHotels.add(widget.itemID);
          await prefs.setStringList('saved_hotel', savedHotels);
          break;
        case 'Property':
          savedRentals.add(widget.itemID);
          await prefs.setStringList('saved_rentals', savedRentals);
          break;
      }

      // Save to database if authenticated
      if (authProvider.isAuthenticated) {
        try {
          await SupabaseService().saveItem(
            authProvider.user!.userID,
            widget.itemID,
          );
        } catch (e) {
          print('Error saving to database: $e');
          // Revert local state if database save fails
          switch (widget.type) {
            case 'Package':
              savedPackages.remove(widget.itemID);
              await prefs.setStringList('saved_packages', savedPackages);
              break;
            case 'Hotel':
              savedHotels.remove(widget.itemID);
              await prefs.setStringList('saved_hotel', savedHotels);
              break;
            case 'Property':
              savedRentals.remove(widget.itemID);
              await prefs.setStringList('saved_rentals', savedRentals);
              break;
          }
          setState(() {
            _isFavorite = false;
          });
        }
      }
    } else {
      // Remove locally
      switch (widget.type) {
        case 'Package':
          savedPackages.remove(widget.itemID);
          await prefs.setStringList('saved_packages', savedPackages);
          break;
        case 'Hotel':
          savedHotels.remove(widget.itemID);
          await prefs.setStringList('saved_hotel', savedHotels);
          break;
        case 'Property':
          savedRentals.remove(widget.itemID);
          await prefs.setStringList('saved_rentals', savedRentals);
          break;
      }

      // Remove from database if authenticated
      if (authProvider.isAuthenticated) {
        try {
          await SupabaseService().unsaveItem(
            authProvider.user!.userID,
            widget.itemID,
          );
        } catch (e) {
          print('Error removing from database: $e');
          // Revert local state if database removal fails
          switch (widget.type) {
            case 'Package':
              savedPackages.add(widget.itemID);
              await prefs.setStringList('saved_packages', savedPackages);
              break;
            case 'Hotel':
              savedHotels.add(widget.itemID);
              await prefs.setStringList('saved_hotel', savedHotels);
              break;
            case 'Property':
              savedRentals.add(widget.itemID);
              await prefs.setStringList('saved_rentals', savedRentals);
              break;
          }
          setState(() {
            _isFavorite = true;
          });
        }
      }
    }
  }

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

  Future<Widget> _buildCommentInput() async {
    final authProvider = Provider.of<AuthProvider>(context);
    TravelUser? user;
    if (authProvider.isAuthenticated) {
      user = await SupabaseService().getUserData(authProvider.user!.userID);
    }
    if (!authProvider.isAuthenticated) {
      return Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Please sign in to add a review',
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => context.go('/profile'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.plum,
                foregroundColor: AppColors.smokyWhite,
              ),
              child: const Text('Sign In'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Rating selector
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            return IconButton(
              icon: Icon(
                index < _rating ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 32,
              ),
              onPressed: () {
                setState(() {
                  _rating = index + 1;
                });
              },
            );
          }),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            // User Avatar
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(
                  user != null
                      ? user.profilePic
                      : 'https://static.vecteezy.com/system/resources/previews/005/544/718/non_2x/profile-icon-design-free-vector.jpg',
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
                          child: Image.file(
                            File(_selectedImages[index]),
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

  Future<void> _submitComment() async {
    if (_commentController.text.isEmpty) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to add a review')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final supabaseService = SupabaseService();
      final reviewId = const Uuid().v4();
      List<String> uploadedImageUrls = [];

      // First create the review
      final review = Review(
        reviewID: reviewId,
        entityID: widget.itemID,
        userID: authProvider.user!.userID,
        rating: _rating,
        reviewText: _commentController.text,
        imagesUrl: [], // Start with empty images
        date: DateTime.now(),
      );

      // Add the review first
      await supabaseService.addReview(review);

      // Then upload images if any
      if (_selectedImages.isNotEmpty) {
        if (!mounted) return;
        try {
          // Show upload progress
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Uploading images...'),
              duration: Duration(seconds: 1),
            ),
          );

          // Upload images
          uploadedImageUrls = await supabaseService.uploadReviewImages(
            _selectedImages,
            reviewId,
            widget.itemID,
          );

          // Update the review with the image URLs
          review.imagesUrl = uploadedImageUrls;
        } catch (e) {
          print('Error uploading images: $e');
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to upload images: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
          // Continue even if image upload fails
        }
      }

      if (mounted) {
        setState(() {
          _commentController.clear();
          _selectedImages.clear();
          _rating = 0;
        });
        _loadItemDetails(); // Reload to get updated reviews
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Review added successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Error submitting review: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit review: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final List<XFile> pickedFiles = await _imagePicker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
        requestFullMetadata: false,
      );

      if (pickedFiles.isNotEmpty && mounted) {
        setState(() {
          _selectedImages.addAll(pickedFiles.map((file) => file.path));
        });
      }
    } catch (e) {
      print('Error picking images: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to pick images')));
      }
    }
  }

  Future<void> _openLink(String link) async {
    if (link.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Link not available')));
      return;
    }

    try {
      // Check if the link is a file URI and handle it properly
      if (link.startsWith('file:')) {
        final file = File(link.replaceFirst('file://', ''));
        if (await file.exists()) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Local files cannot be opened directly'),
            ),
          );
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('File not found')));
        }
        return;
      }

      // For web URLs, use the standard approach
      final Uri url = Uri.parse(link);
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Could not open link')));
      }
    } catch (e) {
      print('Error opening link: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Invalid link format: $link')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_item == null) {
      return _buildErrorScreen(context);
    }

    return Scaffold(
      backgroundColor: AppColors.smokyWhite,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeroSection(_item!),
                  const SizedBox(height: 10),
                  _buildInfoSection(_item!),
                  const SizedBox(height: 10),
                  _buildBookButton(_item!),
                  const SizedBox(height: 10),
                  _buildDetailsSection(_item!),
                  const SizedBox(height: 10),
                  if (_item is Hotel || _item is Property)
                    _buildAmenitiesSection(_item!),
                  if (_item is Hotel || _item is Property)
                    const SizedBox(height: 10),
                  _buildPreviewSection(_item!),
                  const SizedBox(height: 10),
                  if (_similarItems.isNotEmpty) ...[
                    _buildOtherPricesSection(_similarItems),
                    const SizedBox(height: 10),
                  ],
                  _buildReviewsSection(_item!),
                  const SizedBox(height: 10),
                  _buildBookButton(_item!),
                  const SizedBox(height: 10),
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
                color: AppColors.platinum,
                child: const Icon(Icons.image, color: AppColors.fedora),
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
                  color: Colors.black.withAlpha(125),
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
                color: Colors.white.withAlpha(200),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.provider,
                style: TextStyle(fontSize: 16, color: AppColors.fedora),
              ),
              Row(
                children: [
                  _buildIconButton(Icons.cloud, () {
                    _openLink(item.weather);
                  }),
                  const SizedBox(width: 8),
                  _buildIconButton(
                    Icons.location_on,
                    () => _openLink(
                      item is Property
                          ? item.locationLink
                          : item is Hotel
                          ? item.locationLink
                          : '',
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildIconButton(
                    _isFavorite ? Icons.favorite : Icons.favorite_border,
                    _toggleFavorite,
                  ),
                ],
              ),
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
        child: Icon(icon, color: AppColors.plum),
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
          backgroundColor: AppColors.plum,
          foregroundColor: AppColors.smokyWhite,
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
                                    color: AppColors.plum,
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
                  color: Colors.black.withAlpha(25),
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
                          color: AppColors.plum,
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
    // Check if item is a Hotel or Property to determine if amenities should be shown
    if (item is! Hotel && item is! Property) {
      return const SizedBox.shrink(); // Hide section if not Hotel or Property
    }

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
                              item is Property
                                  ? 'Property Amenities'
                                  : 'Amenities',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.plum,
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.close),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Display amenities in a two-column layout
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < (item.amenities).length; i += 2)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4.0,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          if (widget.type == 'Hotel') ...[
                                            // Only show icon for Package type
                                            Icon(
                                              getAmenityIconData(
                                                (item.amenities[i]).amenityIcon,
                                              ),
                                              size: 18,
                                              color: Colors.grey[700],
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                (item.amenities[i]).amenityName,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ] else ...[
                                            // For Property type, show icon and description
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    (item.amenities[i])
                                                        .amenityName,
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  Text(
                                                    (item.amenities[i])
                                                        .amenityDescription,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 16,
                                    ), // Spacing between columns
                                    Expanded(
                                      child:
                                          i + 1 < (item.amenities).length
                                              ? Row(
                                                children: [
                                                  Icon(
                                                    getAmenityIconData(
                                                      (item.amenities[i + 1])
                                                          .amenityIcon,
                                                    ),
                                                    size: 18,
                                                    color: Colors.grey[700],
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      (item.amenities[i + 1])
                                                          .amenityName,
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              )
                                              : const SizedBox.shrink(), // Empty space if no second item
                                    ),
                                  ],
                                ),
                              ),
                          ],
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
              color: Colors.black.withAlpha(25),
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
                    'Amenities',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.plum,
                    ),
                  ),
                  Text(
                    'See all', // Changed from See more to See all for amenities
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Show a limited number of amenities in the main section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < (item.amenities).take(6).length; i += 2)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Icon(
                                  getAmenityIconData(
                                    (item.amenities[i]).amenityIcon,
                                  ),
                                  size: 18,
                                  color: Colors.grey[700],
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    (item.amenities[i]).amenityName,
                                    style: const TextStyle(fontSize: 16),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16), // Spacing between columns
                          Expanded(
                            child:
                                i + 1 < (item.amenities).take(6).length
                                    ? Row(
                                      children: [
                                        Icon(
                                          getAmenityIconData(
                                            (item.amenities[i + 1]).amenityIcon,
                                          ),
                                          size: 18,
                                          color: Colors.grey[700],
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            (item.amenities[i + 1]).amenityName,
                                            style: const TextStyle(
                                              fontSize: 16,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    )
                                    : const SizedBox.shrink(), // Empty space if no second item
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              if ((item.amenities).length >
                  6) // Indicate if there are more amenities
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    '+${(item.amenities).length - 6} more',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.fedora,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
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
                color: AppColors.plum,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100, // Fixed height for the ListView
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: item.imagesUrl.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (BuildContext context) {
                          return DraggableScrollableSheet(
                            initialChildSize: 0.9,
                            minChildSize: 0.5,
                            maxChildSize: 0.9,
                            builder: (context, scrollController) {
                              return Container(
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(16),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    // Header with close button
                                    Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            'Image Preview',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.close),
                                            onPressed: () => Navigator.pop(context),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Image
                                    Expanded(
                                      child: InteractiveViewer(
                                        minScale: 0.5,
                                        maxScale: 4.0,
                                        child: Image.network(
                                          item.imagesUrl[index],
                                          fit: BoxFit.contain,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              color: AppColors.platinum,
                                              child: const Icon(
                                                Icons.image,
                                                color: AppColors.fedora,
                                                size: 50,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                    child: ClipRRect(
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
                            color: AppColors.platinum,
                            child: const Icon(
                              Icons.image,
                              color: AppColors.fedora,
                            ),
                          );
                        },
                      ),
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
    if (items.isEmpty) {
      return const SizedBox.shrink(); // Return empty widget if no items
    }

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
                color: AppColors.plum,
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
                final item = items[index];
                if (item is Package) {
                  return PackageCard(
                    id: item.id,
                    image: item.mainImage,
                    title: item.middle,
                    top: item.top,
                    buttom: item.buttom,
                    onTap: () {
                      context.push('/details/${item.id}/Package');
                    },
                  );
                } else if (item is Hotel) {
                  return HotelCard(
                    id: item.id,
                    image: item.mainImage,
                    title: item.name,
                    subTitle: item.address,
                    rating: item.rating,
                    onTap: () {
                      context.push('/details/${item.id}/Hotel');
                    },
                  );
                } else if (item is Property) {
                  return PropertyCard(
                    id: item.id,
                    mainImage: item.mainImage,
                    name: item.name,
                    locationLink: item.locationLink,
                    price: item.price,
                    bathrooms: item.bathrooms,
                    bedrooms: item.bedrooms,
                    sleeps: item.sleeps,
                    rating: item.rating,
                    onTap: () {
                      context.push('/details/${item.id}/Property');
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
                color: AppColors.plum,
              ),
            ),
            const SizedBox(height: 12),
            FutureBuilder<Widget>(
              future: _buildCommentInput(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return snapshot.data!;
                }
                return const CircularProgressIndicator();
              },
            ),
            const SizedBox(height: 16),
            _buildReviewsList(item),
          ],
        ),
      ),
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
