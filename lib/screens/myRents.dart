import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../database/supabase_service.dart';
import '../models/RentalProperty.dart';
import '../database/auth_provider.dart';
// Your theme colors here

class MyRentsScreen extends StatefulWidget {
  const MyRentsScreen({super.key});

  @override
  State<MyRentsScreen> createState() => _MyRentsScreenState();
}

class _MyRentsScreenState extends State<MyRentsScreen> {
  List<Property> _rents = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchRents();
  }

  Future<void> _fetchRents() async {
    try {
      final userId = Provider.of<AuthProvider>(context, listen: false).user?.userID;
      if (userId == null) {
        setState(() {
          _loading = false;
        });
        return;
      }
      
      print('Fetching rents for user ID: $userId'); // Debug log
      final rents = await SupabaseService().getUserRents(userId);
      print('Fetched ${rents.length} rents'); // Debug log
      
      setState(() {
        _rents = rents;
        _loading = false;
      });
    } catch (e) {
      print('Error fetching rents: $e'); // Debug log
      setState(() {
        _loading = false;
      });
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: Colors.black),
        title: const Text(
          'My Rents',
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
              : Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: _rents.length,
                        itemBuilder: (context, index) {
                          final rent = _rents[index];
                          return _RentCard(
                            property: rent,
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
                                          onPressed:
                                              () => Navigator.of(
                                                context,
                                              ).pop(false),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed:
                                              () => Navigator.of(
                                                context,
                                              ).pop(true),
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
                            onEdit: () {
                              context.push('/editRent', extra: rent);
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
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
                        onPressed: () {
                          context.push('/addRent');
                        },
                        child: const Text(
                          'Add Rent',
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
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

  const _RentCard({
    required this.property,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl =
        property.imagesUrl.isNotEmpty
            ? property.imagesUrl.first
            : 'https://via.placeholder.com/120'; // fallback image

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                imageUrl,
                width: 100,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.bed, size: 18, color: Colors.purple),
                      Text(
                        ' ${property.bedrooms} Bedroom',
                        style: TextStyle(color: Colors.purple[300]),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.people, size: 18, color: Colors.purple),
                      Text(
                        ' Sleeps ${property.sleeps}',
                        style: TextStyle(color: Colors.purple[300]),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.shower, size: 18, color: Colors.purple),
                      Text(
                        ' ${property.bathrooms} Bathroom',
                        style: TextStyle(color: Colors.purple[300]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${property.price.toStringAsFixed(2)}\$',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete, color: Colors.white),
                  label: const Text(
                    'Delete',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit, color: Colors.white),
                  label: const Text(
                    'Edit',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
