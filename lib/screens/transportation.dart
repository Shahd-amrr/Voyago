import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
// Your theme colors here

@RoutePage()
class TransportationScreen extends StatelessWidget {
  const TransportationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: const Center(child: Text("Trans Screen here.")));
  }
}
