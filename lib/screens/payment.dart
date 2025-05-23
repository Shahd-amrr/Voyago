import 'package:flutter/material.dart';
// Your theme colors here

class PaymentScreen extends StatelessWidget {
  Map<String, Object?> reservation;
  PaymentScreen({super.key, required this.reservation});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Payment Screen',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }
}
