import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/RentalProperty.dart';
import '../database/supabase_service.dart';
import '../database/auth_provider.dart';

class AddRentScreen extends StatefulWidget {
  final Property? property; // null for add, non-null for edit

  const AddRentScreen({super.key, this.property});

  @override
  State<AddRentScreen> createState() => _AddRentScreenState();
}

class _AddRentScreenState extends State<AddRentScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _description;
  late double _price;
  late int _bedrooms;
  late int _sleeps;
  late int _bathrooms;
  late String _imageUrl;

  @override
  void initState() {
    super.initState();
    final p = widget.property;
    _name = p?.name ?? '';
    _description = p?.description ?? '';
    _price = p?.price ?? 0.0;
    _bedrooms = p?.bedrooms ?? 1;
    _sleeps = p?.sleeps ?? 1;
    _bathrooms = p?.bathrooms ?? 1;
    _imageUrl = (p?.imagesUrl.isNotEmpty ?? false) ? p!.imagesUrl.first : '';
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.property != null;
    final userId =
        Provider.of<AuthProvider>(context, listen: false).user?.userID;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: Colors.black),
        title: Text(
          isEdit ? 'Edit Rent' : 'Add Rent',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 32,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: _name,
                  decoration: const InputDecoration(labelText: 'Title'),
                  onChanged: (val) => _name = val,
                  validator:
                      (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: _description,
                  decoration: const InputDecoration(labelText: 'Description'),
                  onChanged: (val) => _description = val,
                  validator:
                      (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: _price == 0.0 ? '' : _price.toString(),
                  decoration: const InputDecoration(labelText: 'Price'),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => _price = double.tryParse(val) ?? 0.0,
                  validator:
                      (val) =>
                          val == null || double.tryParse(val) == null
                              ? 'Enter a valid price'
                              : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: _bedrooms.toString(),
                  decoration: const InputDecoration(labelText: 'Bedrooms'),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => _bedrooms = int.tryParse(val) ?? 1,
                  validator:
                      (val) =>
                          val == null || int.tryParse(val) == null
                              ? 'Enter a valid number'
                              : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: _sleeps.toString(),
                  decoration: const InputDecoration(labelText: 'Sleeps'),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => _sleeps = int.tryParse(val) ?? 1,
                  validator:
                      (val) =>
                          val == null || int.tryParse(val) == null
                              ? 'Enter a valid number'
                              : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: _bathrooms.toString(),
                  decoration: const InputDecoration(labelText: 'Bathrooms'),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => _bathrooms = int.tryParse(val) ?? 1,
                  validator:
                      (val) =>
                          val == null || int.tryParse(val) == null
                              ? 'Enter a valid number'
                              : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: _imageUrl,
                  decoration: const InputDecoration(labelText: 'Image URL'),
                  onChanged: (val) => _imageUrl = val,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(32),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        final property = Property(
                          id:
                              isEdit
                                  ? widget.property!.id
                                  : '', // Generate new ID for add
                          name: _name,
                          description: _description,
                          price: _price,
                          bedrooms: _bedrooms,
                          sleeps: _sleeps,
                          bathrooms: _bathrooms,
                          imagesUrl: _imageUrl.isNotEmpty ? [_imageUrl] : [],
                          // Add other required fields and defaults as needed
                          mainImage: _imageUrl,
                          //city: '',
                          //country: '',
                          locationLink: '',
                          securityDeposit: 0,
                        );
                        final service = SupabaseService();
                        if (isEdit) {
                          await service.updateProperty(property);
                        } else {
                          await service.createProperty(property);
                        }
                        Navigator.of(
                          context,
                        ).pop(true); // Return to previous screen
                      }
                    },
                    child: Text(
                      isEdit ? 'Save Changes' : 'Add Rent',
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
