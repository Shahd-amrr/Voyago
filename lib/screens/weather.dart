import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
// Your theme colors here


@RoutePage()
class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Weather Screen',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }
}
