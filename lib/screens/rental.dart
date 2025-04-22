import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
// Your theme colors here

@RoutePage()
class RentalScreen extends StatelessWidget {
  const RentalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Rental")),
      body: const Center(child: Text("Rental Screen here.")),
    );
  }
}
