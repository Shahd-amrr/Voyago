import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
// Your theme colors here

@RoutePage()
class TransportationScreen extends StatelessWidget {
  const TransportationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Trans")),
      body: const Center(child: Text("Trans Screen here.")),
    );
  }
}
