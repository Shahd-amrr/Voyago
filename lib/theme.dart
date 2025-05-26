import 'package:flutter/material.dart';
import 'font.dart';

class AppColors {
  // Light Theme Colors
  static const plum = Color(0xFF8F5491);
  static const africanViolet = Color(0xFFB57DB0);
  static const fedora = Color(0xFF7B6F7B);
  static const thistle = Color(0xFFD7B9D5);
  static const codGray = Color(0xFF151315);
  static const smokyWhite = Color(0xFFF2F2F2);
  static const platinum = Color(0xFFD9D9D9);

  // Dark Theme Colors
  static const darkPrimary = Color(0xFF8E44AD);
  static const darkBackground = Color(0xFF1C1C1E);
  static const darkText = Color(0xFFECECEC);
}

final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: AppColors.plum,
  scaffoldBackgroundColor: AppColors.smokyWhite,
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.smokyWhite,
    elevation: 0,
    iconTheme: IconThemeData(color: AppColors.plum),
    actionsIconTheme: IconThemeData(
      color: AppColors.thistle,
    ), // Unselected icon color
    titleTextStyle: TextStyle(color: AppColors.fedora, fontSize: 20),
  ),
  textTheme: const TextTheme(bodyMedium: TextStyle(color: AppColors.codGray)),
  colorScheme: const ColorScheme.light(
    primary: AppColors.plum,
    surface: AppColors.smokyWhite,
  ),
);

final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: AppColors.darkPrimary,
  scaffoldBackgroundColor: AppColors.smokyWhite,
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.smokyWhite,
    elevation: 0,
    iconTheme: IconThemeData(color: AppColors.darkPrimary),
    actionsIconTheme: IconThemeData(
      color: AppColors.thistle,
    ), // Unselected icon color
    titleTextStyle: TextStyle(color: AppColors.darkText, fontSize: 20),
  ),
  textTheme: TextTheme(
    displayLarge: AppTextStyles.header.copyWith(color: AppColors.codGray),
    titleLarge: AppTextStyles.title.copyWith(color: AppColors.codGray),
    titleMedium: AppTextStyles.subtitleBold.copyWith(color: AppColors.codGray),
    bodyMedium: AppTextStyles.text.copyWith(color: AppColors.codGray),
    labelLarge: AppTextStyles.labelText.copyWith(color: AppColors.codGray),
    bodySmall: AppTextStyles.smallText.copyWith(color: AppColors.codGray),
  ),
  colorScheme: const ColorScheme.dark(
    primary: AppColors.plum,
    surface: AppColors.smokyWhite,
  ),
);
