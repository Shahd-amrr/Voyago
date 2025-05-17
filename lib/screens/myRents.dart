import 'package:flutter/material.dart';
// Your theme colors here

class MyRentsScreen extends StatelessWidget {
  const MyRentsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'My Rents Screen',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }
}
