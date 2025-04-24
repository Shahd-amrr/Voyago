import 'package:flutter/material.dart';
// Your theme colors here

class PackageDetailsScreen extends StatelessWidget {
  const PackageDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Offer Details")),
      body: const Center(
        child: Text("Details about the package offer go here."),
      ),
    );
  }
}
