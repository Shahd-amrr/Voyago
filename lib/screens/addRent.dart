import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:voyago/models/city.dart';
import 'dart:io';
import '../models/amenity.dart';
import '../models/currency.dart';
import '../models/rentalProperty.dart';
import '../database/supabase_service.dart';
import '../theme.dart';
import 'package:provider/provider.dart';
import '../database/auth_provider.dart';

class AddRentScreen extends StatefulWidget {
  final Property? property;
  const AddRentScreen({super.key, this.property});

  @override
  State<AddRentScreen> createState() => _AddRentScreenState();
}

class _AddRentScreenState extends State<AddRentScreen> {
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _bedroomsController = TextEditingController();
  final _bathroomsController = TextEditingController();
  final _sleepsController = TextEditingController();
  final _securityDepositController = TextEditingController();
  Currency? _userCurrency;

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

  String? _mainImage;
  List<File> _previewImages = [];
  final ImagePicker _picker = ImagePicker();
  final supabaseService = SupabaseService();

  List<Amenity> _amenities = [];
  List<Amenity> _availableAmenities = [];
  bool _isLoadingAmenities = true;

  // Add this field to track existing images
  List<Map<String, dynamic>> _existingImages = [];

  // Add this field to track deleted images
  List<String> _deletedImageIds = [];

  // Add this field to track deleted images with their full data
  List<Map<String, dynamic>> _deletedImages = [];

  // Add this field to track loading state
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.property != null) {
      _titleController.text = widget.property!.name;
      _priceController.text = NumberFormat.decimalPattern().format(
        supabaseService.convertPrice(
          double.parse(widget.property!.price.toString()),
          _userCurrency?.currencyCode ?? '',
        ),
      );

      _descriptionController.text = widget.property!.description;
      _bedroomsController.text = widget.property!.bedrooms.toString();
      _bathroomsController.text = widget.property!.bathrooms.toString();
      _sleepsController.text = widget.property!.sleeps.toString();
      _securityDepositController.text = NumberFormat.decimalPattern().format(
        supabaseService.convertPrice(
          double.parse(widget.property!.securityDeposit.toString()),
          _userCurrency?.currencyCode ?? '',
        ),
      );
      _amenities = widget.property!.amenities;

      // Load existing images
      _loadExistingImages();
    }
    _loadAvailableAmenities();
    _loadUserCurrency();
  }

  Future<void> _loadUserCurrency() async {
    _userCurrency = await _getCurrency(context);
    setState(() {});
  }

  Future<void> _loadAvailableAmenities() async {
    try {
      setState(() => _isLoadingAmenities = true);
      final response = await supabaseService.getAmenities();

      setState(() {
        _availableAmenities = response;
        _isLoadingAmenities = false;
      });
    } catch (e) {
      print('Error loading amenities: $e');
      setState(() => _isLoadingAmenities = false);
    }
  }

  Future<void> _loadExistingImages() async {
    if (widget.property != null) {
      try {
        final response = await supabaseService.client
            .from('Images')
            .select('*')
            .eq('EntityID', widget.property!.id);

        setState(() {
          _existingImages = List<Map<String, dynamic>>.from(response);
        });
      } catch (e) {
        print('Error loading existing images: $e');
      }
    }
  }

  Future<void> _deleteImage(int index, bool isExisting) async {
    try {
      if (isExisting) {
        // Store the full image data before removing
        final image = _existingImages[index];
        _deletedImages.add(image);
        _deletedImageIds.add(image['ImageID']);
        setState(() {
          _existingImages.removeAt(index);
        });
      } else {
        // Remove from local list
        setState(() {
          _previewImages.removeAt(index - _existingImages.length);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error removing image: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _restoreImage(int index) {
    final image = _deletedImages[index];
    setState(() {
      _existingImages.add(image);
      _deletedImageIds.remove(image['ImageID']);
      _deletedImages.removeAt(index);
    });
  }

  // Add this method to show the restore dialog
  void _showRestoreImagesDialog() {
    if (_deletedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No deleted images to restore'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder:
          (BuildContext dialogContext) => AlertDialog(
            title: const Text('Restore Deleted Images'),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _deletedImages.length,
                itemBuilder: (context, index) {
                  final image = _deletedImages[index];
                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(
                        image['ImageURL'],
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text('Image ${index + 1}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.restore),
                      onPressed: () {
                        _restoreImage(index);
                        context.pop();
                      },
                    ),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  Future<void> _pickMainImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    final mainImageUrl = await supabaseService.uploadMainImage(
      File(image!.path),
    );

    setState(() {
      _mainImage = mainImageUrl;
      widget.property?.mainImage = mainImageUrl;
    });
  }

  Future<void> _pickPreviewImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    setState(() {
      _previewImages.addAll(images.map((image) => File(image.path)));
    });
  }

  void _showAddAmenityDialog() {
    String amenityName = '';
    String amenityDescription = '';
    String amenityIcon = '';

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Add Amenity'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Amenity Name'),
                  onChanged: (value) {
                    amenityName = value;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Description'),
                  onChanged: (value) {
                    amenityDescription = value;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Icon (e.g., wifi, tv, kitchen)',
                  ),
                  onChanged: (value) {
                    amenityIcon = value;
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (amenityName.isNotEmpty) {
                    try {
                      final response = await supabaseService.addAmenity(
                        Amenity(
                          amenityID: "",
                          amenityName: amenityName,
                          amenityDescription: amenityDescription,
                          amenityIcon: amenityIcon,
                        ),
                      );

                      setState(() {
                        _amenities.add(response);
                        _availableAmenities.add(response);
                      });
                      context.pop();
                    } catch (e) {
                      print('Error adding amenity: $e');
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Error adding amenity: ${e.toString()}',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.plum,
                ),
                child: const Text('Add', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );
  }

  void _showSelectAmenityDialog() {
    showDialog(
      context: context,
      builder:
          (BuildContext dialogContext) => AlertDialog(
            title: const Text('Select Amenity'),
            content: SizedBox(
              width: double.maxFinite,
              child:
                  _isLoadingAmenities
                      ? const Center(child: CircularProgressIndicator())
                      : StatefulBuilder(
                        builder: (context, setState) {
                          return ListView.builder(
                            shrinkWrap: true,
                            itemCount: _availableAmenities.length,
                            itemBuilder: (context, index) {
                              final amenity = _availableAmenities[index];
                              final isSelected = _amenities.any(
                                (a) => a.amenityID == amenity.amenityID,
                              );

                              return ListTile(
                                title: Text(amenity.amenityName),
                                subtitle: Text(amenity.amenityDescription),
                                trailing:
                                    isSelected
                                        ? const Icon(
                                          Icons.check,
                                          color: Colors.green,
                                        )
                                        : const Icon(Icons.add),
                                onTap: () {
                                  setState(() {
                                    if (isSelected) {
                                      _amenities.removeWhere(
                                        (a) => a.amenityID == amenity.amenityID,
                                      );
                                    } else {
                                      _amenities.add(amenity);
                                    }
                                  });
                                  this.setState(() {});
                                },
                              );
                            },
                          );
                        },
                      ),
            ),
            actions: [
              TextButton(
                onPressed: _showAddAmenityDialog,
                child: const Text('Add New'),
              ),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Done'),
              ),
            ],
          ),
    );
  }

  void _removeAmenityItem(int index) {
    setState(() {
      _amenities.removeAt(index);
    });
  }

  tem(int index) {
    setState(() {
      _amenities.removeAt(index);
    });
  }

  Future<void> _saveProperty() async {
    if (_isSaving) return; // Prevent multiple saves

    setState(() {
      _isSaving = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = await supabaseService.getUserData(authProvider.user!.userID);

      // Generate a new UUID for the property if it's a new one
      final propertyId = widget.property?.id ?? const Uuid().v4();

      // Upload preview images if there are any
      List<String> previewImageUrls = [];
      if (_previewImages.isNotEmpty) {
        previewImageUrls = await supabaseService.uploadPreviewImages(
          _previewImages,
          propertyId,
        );
      }

      // Create property data
      final property = Property(
        id: propertyId,
        name: _titleController.text,
        city:
            widget.property?.city ??
            City(
              cityID: user.cityID,
              countryID: "",
              cityName: "",
              cityCode: "",
            ),
        description: _descriptionController.text,
        price:
            _priceController.text.isNotEmpty
                ? NumberFormat.decimalPattern()
                    .parse(_priceController.text)
                    .toDouble()
                : 0.0,
        mainImage: widget.property?.mainImage ?? '',
        imagesUrl: previewImageUrls,
        provider: user.name,
        bedrooms:
            _bedroomsController.text.isNotEmpty
                ? int.parse(_bedroomsController.text)
                : 1,
        bathrooms:
            _bathroomsController.text.isNotEmpty
                ? int.parse(_bathroomsController.text)
                : 1,
        sleeps:
            _sleepsController.text.isNotEmpty
                ? int.parse(_sleepsController.text)
                : 1,
        securityDeposit:
            _securityDepositController.text.isNotEmpty
                ? NumberFormat.decimalPattern()
                    .parse(_securityDepositController.text)
                    .toDouble()
                : 0.0,
        amenities: _amenities,
        reviews: [],
        locationLink: '',
        weather: '',
      );

      if (widget.property == null) {
        // Create new property
        await supabaseService.createProperty(property);

        // Add amenities to the facility
        for (var amenity in _amenities) {
          await supabaseService.addFacilityAmenity(
            facilityId: property.id,
            amenityId: amenity.amenityID,
          );
        }
      } else {
        // Update existing property
        await supabaseService.updateProperty(property);

        // Remove all existing amenities
        for (var amenity in widget.property!.amenities) {
          await supabaseService.removeFacilityAmenity(
            facilityId: property.id,
            amenityId: amenity.amenityID,
          );
        }

        // Add new amenities
        for (var amenity in _amenities) {
          await supabaseService.addFacilityAmenity(
            facilityId: property.id,
            amenityId: amenity.amenityID,
          );
        }

        // Delete removed images
        for (var imageId in _deletedImageIds) {
          await supabaseService.deleteImage(imageId);
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Property saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop(true);
      }
    } catch (e) {
      if (mounted) {
        print('Error saving property: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving property: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.smokyWhite,
      appBar: AppBar(
        backgroundColor: AppColors.smokyWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 24),
          onPressed: () => context.pop(),
        ),
        title: Text(
          widget.property == null ? 'Add Rent' : 'Edit Rent',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main Image Section
              Container(
                margin: const EdgeInsets.only(bottom: 16),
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
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickMainImage,
                      child: Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          image:
                              _mainImage != null
                                  ? DecorationImage(
                                    image:
                                        _mainImage!.startsWith('http')
                                            ? NetworkImage(_mainImage!)
                                            : FileImage(File(_mainImage!))
                                                as ImageProvider,
                                    fit: BoxFit.cover,
                                  )
                                  : widget.property?.mainImage != null
                                  ? DecorationImage(
                                    image: NetworkImage(
                                      widget.property!.mainImage,
                                    ),
                                    fit: BoxFit.cover,
                                  )
                                  : null,
                        ),
                        child:
                            _mainImage == null &&
                                    widget.property?.mainImage == null
                                ? const Icon(
                                  Icons.add_a_photo,
                                  size: 50,
                                  color: Colors.grey,
                                )
                                : null,
                      ),
                    ),
                  ],
                ),
              ),

              // Title and Price Section
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _priceController,
                      onSubmitted: (value) {
                        _securityDepositController
                            .text = NumberFormat.decimalPattern().format(
                          supabaseService.convertPrice(
                            double.parse(_securityDepositController.text),
                            _userCurrency?.currencyCode ?? '',
                          ),
                        );
                      },
                      decoration: InputDecoration(
                        labelText: 'Price',
                        border: const OutlineInputBorder(),
                        suffixText: ' ${_userCurrency?.currencySymbol ?? "\$"}',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),

              // Details Section
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Details',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.plum,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 5,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _bedroomsController,
                            decoration: const InputDecoration(
                              labelText: 'Bedrooms',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _bathroomsController,
                            decoration: const InputDecoration(
                              labelText: 'Bathrooms',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _sleepsController,
                            decoration: const InputDecoration(
                              labelText: 'Sleeps',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _securityDepositController,
                            onSubmitted: (value) {
                              _securityDepositController
                                  .text = NumberFormat.decimalPattern().format(
                                supabaseService.convertPrice(
                                  double.parse(_securityDepositController.text),
                                  _userCurrency?.currencyCode ?? '',
                                ),
                              );
                            },
                            decoration: InputDecoration(
                              labelText: 'Security Deposit',
                              border: OutlineInputBorder(),
                              suffixText:
                                  ' ${_userCurrency?.currencySymbol ?? "E"}',
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Amenities Section
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Amenities',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.plum,
                          ),
                        ),
                        TextButton(
                          onPressed: _showSelectAmenityDialog,
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_isLoadingAmenities)
                      const Center(child: CircularProgressIndicator())
                    else
                      ..._amenities.asMap().entries.map((entry) {
                        final index = entry.key;
                        final amenity = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey[200]!),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            amenity.amenityName,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            amenity.amenityDescription,
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed:
                                          () => _removeAmenityItem(index),
                                      color: Colors.red,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),

              // Preview Images Section
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Preview Images',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.plum,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _showRestoreImagesDialog,
                          icon: const Icon(
                            Icons.restore,
                            color: AppColors.plum,
                          ),
                          label: Text(
                            'Restore (${_deletedImages.length})',
                            style: const TextStyle(color: AppColors.plum),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 100,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount:
                            _existingImages.length + _previewImages.length + 1,
                        separatorBuilder:
                            (context, index) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          if (index ==
                              _existingImages.length + _previewImages.length) {
                            return GestureDetector(
                              onTap: _pickPreviewImages,
                              child: Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.add_a_photo,
                                  color: Colors.grey,
                                ),
                              ),
                            );
                          }

                          final isExisting = index < _existingImages.length;
                          final imageUrl =
                              isExisting
                                  ? _existingImages[index]['ImageURL']
                                  : null;
                          final imageFile =
                              !isExisting
                                  ? _previewImages[index -
                                      _existingImages.length]
                                  : null;

                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child:
                                    imageUrl != null
                                        ? Image.network(
                                          imageUrl,
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                        )
                                        : Image.file(
                                          imageFile!,
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                        ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () => _deleteImage(index, isExisting),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProperty,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.plum,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child:
                      _isSaving
                          ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                          : Text(
                            widget.property == null
                                ? 'Add Rent'
                                : 'Save Changes',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _bedroomsController.dispose();
    _bathroomsController.dispose();
    _sleepsController.dispose();
    _securityDepositController.dispose();
    super.dispose();
  }
}
