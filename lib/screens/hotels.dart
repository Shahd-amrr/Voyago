import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
// Your theme colors here

@RoutePage()
class HotelsScreen extends StatelessWidget {
  const HotelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Hotels")),
      body: const Center(child: Text("Hotels Screen here.")),
    );
  }
}
