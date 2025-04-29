import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/user.dart';
import '../models/reservation.dart';

class ConfirmationScreen extends StatelessWidget {
  //final User user;
  //final Reservation reservation;
  final String itemID;
  final String type;

  const ConfirmationScreen({
    super.key,
    //required this.user,
    //required this.reservation,
    required this.itemID,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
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
                      Navigator.pop(context);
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
                      _buildFullWidthField(
                        'Name',
                        /*user.fullName*/ "Login Ahmed Mohamad Mahmoud Ali Ibrahim El Naggar",
                      ),
                      const SizedBox(height: 16),

                      // Email and phone in a row
                      Row(
                        children: [
                          Expanded(
                            child: _buildField(
                              'Email',
                              /*user.email*/ "logy@travel.com",
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildField(
                              'Mobile Number',
                              /*user.mobileNumber*/ "01127725346",
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (type != 'Package')
                        _buildFullWidthField(
                          type,
                          /*reservation.provider*/ "The London West Hollywood at Beverly Hills",
                        ),
                      if (type != 'Package') const SizedBox(height: 16),

                      // Dates in a row
                      Row(
                        children: [
                          Expanded(
                            child: _buildField(
                              'Check-in Date',
                              /*reservation.departureDate*/ DateTime.now()
                                  .toString(),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildField(
                              'Check-out Date',
                              /*reservation.arrivalDate*/ DateTime.now()
                                  .add(const Duration(days: 10))
                                  .toString(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (type == 'Package')
                        // Company and hotel in a row
                        Row(
                          children: [
                            Expanded(
                              child: _buildField(
                                'Tourism Company',
                                /*reservation.tourismCompany*/ "Flamingo-Tripss",
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildField(
                                'Hotel',
                                /*reservation.hotel*/ "Adrar and azwar",
                              ),
                            ),
                          ],
                        ),
                      if (type == 'Package') const SizedBox(height: 16),

                      if (type == 'Package')
                        // From and to in a row
                        Row(
                          children: [
                            Expanded(
                              child: _buildField(
                                'From',
                                /*reservation.from*/ "Alexandria",
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildField(
                                'To',
                                /*reservation.to*/ "Siwa oasis",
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
                                /*reservation.rooms*/ "1",
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildField(
                                'Adults',
                                /*reservation.adults*/ "2",
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildField(
                                'Child',
                                /*user.children*/ "1",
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
                              /*reservation.price*/ "600\$",
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildRowField(
                              'Days',
                              /*reservation.days*/ "5",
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
                  onPressed: () {
                    // Handle confirmation
                    //context.push('/payment' /*/${widget.reservation}*/);
                    String title = "Booked!";
                    String message =
                        "All Set!, You will receive email shortly.";
                    context.push('/done/$title/$message');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple[500],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text('Confirm', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method to build a full-width field
  Widget _buildFullWidthField(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.purple[300]!),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 16, color: Colors.purple[700]),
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

  // Helper method to build a field
  Widget _buildField(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.purple[300]!),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 16, color: Colors.purple[700]),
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
        border: Border.all(color: Colors.purple[300]!),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 16, color: Colors.purple[700]),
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
