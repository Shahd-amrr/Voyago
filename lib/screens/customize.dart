import 'package:flutter/material.dart';
// Your theme colors here

class CustomizeScreen extends StatelessWidget {
  const CustomizeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Customize Screen',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }
}
