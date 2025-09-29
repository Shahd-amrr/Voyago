import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../database/auth_provider.dart';
import '../models/city.dart';
import '../database/supabase_service.dart';
import 'package:voyago/theme.dart';


final class ConfirmationScreen extends StatefulWidget {
  final Map<String, Object?> reservation;
  final Map<String, dynamic> extra;

  const ConfirmationScreen({
    super.key,
    required this.reservation,
    required this.extra,
  });

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  bool _isLoading = false;
  final SupabaseService _supabaseService = SupabaseService();

  @override
  Widget build(BuildContext context) {
    final String type = widget.reservation['EntityTypeID'].toString();
    final userId =
        Provider.of<AuthProvider>(context, listen: false).user?.userID;

    return FutureBuilder(
      future: _supabaseService.getUserData(userId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Error: ${snapshot.error}')),
          );
        }
        final user = snapshot.data;

        return Scaffold(
          backgroundColor: Colors.grey[100],
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with title and close button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Confirmation',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 32),
                        onPressed: () {
                          context.pop();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Confirmation message
                  const Text(
                    'Please confirm the following data',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 24),

                  // Booking details
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // Full name
                          _buildFullWidthField('Name', user!.name),
                          const SizedBox(height: 16),

                          // Email and phone in a row
                          Row(
                            children: [
                              Expanded(child: _buildField('Email', user.email)),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildField(
                                  'Mobile Number',
                                  user.mobileNumber.isNotEmpty
                                      ? user.mobileNumber
                                      : "Not Provided",
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          if (type != 'Package')
                            _buildFullWidthField(
                              type,
                              widget.extra['name'] ?? "Hotel Name",
                            ),
                          if (type != 'Package') const SizedBox(height: 16),

                          if (type == 'Package')
                            _buildFullWidthField(
                              'Hotel Selected',
                              widget.extra['hotel'],
                            ),
                          const SizedBox(height: 16),

                          // Dates in a row
                          Row(
                            children: [
                              Expanded(
                                child: _buildField(
                                  'Check-in Date',
                                  DateFormat("dd/MM/yyyy").format(
                                    widget.reservation['StartDate'] as DateTime,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildField(
                                  'Check-out Date',
                                  DateFormat("dd/MM/yyyy").format(
                                    widget.reservation['EndDate'] as DateTime,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          if (type == 'Package')
                            _buildFullWidthField(
                              'Tourism Company',
                              widget.extra['provider'].toString(),
                            ),
                          if (type == 'Package') const SizedBox(height: 16),

                          if (type == 'Package')
                            // From and to in a row
                            Row(
                              children: [
                                Expanded(
                                  child: _buildField(
                                    'From',
                                    (widget.reservation['From'] as City)
                                        .cityName,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildField(
                                    'To',
                                    widget.reservation["EntityTypeID"] ==
                                            "Package"
                                        ? (widget.reservation['To']
                                                as List<City>)
                                            .map((city) => city.cityName)
                                            .join(', ')
                                        : (widget.reservation['To'] as City)
                                            .cityName,
                                  ),
                                ),
                              ],
                            ),
                          if (type == 'Package') const SizedBox(height: 16),

                          if (type != 'Property')
                            // Rooms, adults, and children in a row
                            Row(
                              children: [
                                Expanded(
                                  child: _buildField(
                                    'Rooms',
                                    (widget.reservation['Rooms'] ?? "0")
                                        .toString(),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildField(
                                    'Adults',
                                    (widget.reservation['Adults'] ?? "0")
                                        .toString(),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildField(
                                    'Child',
                                    (widget.reservation['Children'] ?? "0")
                                        .toString(),
                                  ),
                                ),
                              ],
                            ),
                          if (type != 'Property') const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: _buildRowField(
                                  'Price',
                                  (widget.reservation['Rooms'] ?? "0")
                                      .toString(),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildRowField(
                                  'Days',
                                  (widget.reservation['EndDate'] as DateTime)
                                      .difference(
                                        widget.reservation['StartDate']
                                            as DateTime,
                                      )
                                      .inDays
                                      .toString(),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Confirm button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed:
                          _isLoading
                              ? null
                              : () async {
                                setState(() {
                                  _isLoading = true;
                                });
                                try {
                                  final reserveDatabase =
                                      Map<String, dynamic>.from(
                                        widget.reservation,
                                      );

                                  reserveDatabase['UserID'] = userId;

                                  // Convert City objects to their IDs
                                  if (reserveDatabase['From'] is City) {
                                    reserveDatabase['From'] =
                                        (reserveDatabase['From'] as City)
                                            .cityID;
                                  }

                                  if (reserveDatabase['To'] is List<City>) {
                                    reserveDatabase['To'] =
                                        (reserveDatabase['To'] as List<City>)[0]
                                            .cityID;
                                  } else if (reserveDatabase['To'] is City) {
                                    reserveDatabase['To'] =
                                        (reserveDatabase['To'] as City).cityID;
                                  }

                                  reserveDatabase['StartDate'] =
                                      (reserveDatabase['StartDate'] as DateTime)
                                          .toIso8601String();
                                  reserveDatabase['EndDate'] =
                                      (reserveDatabase['EndDate'] as DateTime)
                                          .toIso8601String();

                                  await _supabaseService.createReservation(
                                    reserveDatabase,
                                  );
                                  if (!mounted) return;
                                  if (reserveDatabase['TotalPrice'] == 0) {
                                    context.push(
                                      '/done/Booked!/All Set!, You will receive email shortly.',
                                    );
                                    return;
                                  }
                                  context.push(
                                    '/payment',
                                    extra: widget.reservation,
                                  );
                                } finally {
                                  if (mounted) {
                                    setState(() {
                                      _isLoading = false;
                                    });
                                  }
                                }
                              },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.plum,
                        foregroundColor: AppColors.smokyWhite,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child:
                          _isLoading
                              ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                              : const Text(
                                'Confirm',
                                style: TextStyle(fontSize: 18),
                              ),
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

  // Helper method to build a full-width field
  Widget _buildFullWidthField(String label, String value) {
    return SizedBox(
      width: double.infinity,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color:AppColors.plum),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 16, color:AppColors.plum),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to build a field
  Widget _buildField(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.plum),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 16, color: AppColors.plum),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildRowField(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.plum),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 16, color: AppColors.plum),
          ),
          const SizedBox(width: 20),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
