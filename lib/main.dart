import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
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
    final _appRouter = AppRouter();

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: appThemeMode,
      routerConfig: _appRouter.config(),
    );
  }
}
