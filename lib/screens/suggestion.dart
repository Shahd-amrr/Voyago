import 'package:flutter/material.dart';
// Your theme colors here

class SuggestionScreen extends StatelessWidget {
  const SuggestionScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Suggestion Screen',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }
}
