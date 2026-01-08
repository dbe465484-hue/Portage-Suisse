import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color.fromARGB(255, 5, 126, 67);
  static const Color secondary = Color(0xFF17A2B8);
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGrey = Color(0xFFF5F5F5); 
  static const Color darkGrey = Color(0xFF666666);
  static const Color black = Color(0xFF000000);
  static const Color error = Color(0xFFE57373);
  
  // ==couleurs manquantes
  static const Color background = Color(0xFFF8F9FA);
  static const Color border = Color(0xFFE5E5E5);
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
}

class AppStyles {
  static const TextStyle titleStyle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
  );

  static const TextStyle subtitleStyle = TextStyle(
    fontSize: 16,
    color: AppColors.darkGrey,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle buttonTextStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  static const TextStyle linkTextStyle = TextStyle(
    fontSize: 14,
    color: AppColors.primary,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle errorTextStyle = TextStyle(
    fontSize: 14,
    color: AppColors.error,
  );
}

class AppDimensions {
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
  
  // Ajout espacements
  static const double spacingSmall = 8.0;
  static const double spacingMedium = 16.0;
  static const double spacingLarge = 24.0;
  static const double spacingXLarge = 32.0;
  
  static const double borderRadius = 8.0;
  static const double buttonHeight = 56.0;
  static const double textFieldHeight = 56.0;
}