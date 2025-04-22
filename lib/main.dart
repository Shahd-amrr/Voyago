import 'package:flutter/material.dart';
import 'navigation/router.dart'; // your auto_route configuration file
import 'theme.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final ThemeMode appThemeMode = ThemeMode.system;

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appRouter = AppRouter();

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: appThemeMode,
      routerConfig: appRouter.config(),
    );
  }
}
