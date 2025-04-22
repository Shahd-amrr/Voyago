import 'package:flutter/material.dart';
import 'font.dart';

class AppColors {
  // Light Theme Colors
  static const Plum = Color(0xFF8F5491);
  static const AfricanViolet = Color(0xFFB57DB0);
  static const Fedora = Color(0xFF7B6F7B);
  static const Thistle = Color(0xFFD7B9D5);
  static const CodGray = Color(0xFF151315);
  static const SmokyWhite = Color(0xFFF2F2F2);
  static const Platinum = Color(0xFFD9D9D9);

  // Dark Theme Colors
  static const darkPrimary = Color(0xFF8E44AD);
  static const darkBackground = Color(0xFF1C1C1E);
  static const darkText = Color(0xFFECECEC);
}

final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: AppColors.Plum,
  scaffoldBackgroundColor: AppColors.SmokyWhite,
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.SmokyWhite,
    elevation: 0,
    iconTheme: IconThemeData(color: AppColors.Plum),
    actionsIconTheme: IconThemeData(
      color: AppColors.Thistle,
    ), // Unselected icon color
    titleTextStyle: TextStyle(color: AppColors.Fedora, fontSize: 20),
  ),
  textTheme: const TextTheme(bodyMedium: TextStyle(color: AppColors.CodGray)),
  colorScheme: const ColorScheme.light(
    primary: AppColors.Plum,
    surface: AppColors.SmokyWhite,
  ),
);

final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: AppColors.darkPrimary,
  scaffoldBackgroundColor: AppColors.SmokyWhite,
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.SmokyWhite,
    elevation: 0,
    iconTheme: IconThemeData(color: AppColors.darkPrimary),
    actionsIconTheme: IconThemeData(
      color: AppColors.Thistle,
    ), // Unselected icon color
    titleTextStyle: TextStyle(color: AppColors.darkText, fontSize: 20),
  ),
  textTheme: TextTheme(
    displayLarge: AppTextStyles.header.copyWith(color: AppColors.CodGray),
    titleLarge: AppTextStyles.title.copyWith(color: AppColors.CodGray),
    titleMedium: AppTextStyles.subtitleBold.copyWith(color: AppColors.CodGray),
    bodyMedium: AppTextStyles.text.copyWith(color: AppColors.CodGray),
    labelLarge: AppTextStyles.labelText.copyWith(color: AppColors.CodGray),
    bodySmall: AppTextStyles.smallText.copyWith(color: AppColors.CodGray),
  ),
  colorScheme: const ColorScheme.dark(
    primary: AppColors.Plum,
    surface: AppColors.SmokyWhite,
  ),
);
