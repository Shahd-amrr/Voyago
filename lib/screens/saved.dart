import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
// Your theme colors here


@RoutePage()
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Saved Items',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }
}
