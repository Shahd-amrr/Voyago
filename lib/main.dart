import 'package:flutter/material.dart';
import 'navigation/router.dart'; // Updated import for go_router configuration
import 'theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  final ThemeMode appThemeMode = ThemeMode.system;

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: appThemeMode,
      routerConfig: router, // Using go_router configuration
    );
  }
}