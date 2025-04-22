import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
// Your theme colors here

@RoutePage()
class PackagesScreen extends StatelessWidget {
  const PackagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Packages")),
      body: const Center(child: Text("Packages Screen here.")),
    );
  }
}
