import 'package:flutter/material.dart';

class AppColors {
  // === DARK MODE (défaut) ===
  static const background     = Color(0xFF0A0A0A);  
  static const surface        = Color(0xFF141414); 
  static const surfaceVariant = Color(0xFF1F1F1F); 
  static const border         = Color(0xFF2A2A2A);  

  static const primary        = Color(0xFFFFFFFF); 
  static const primaryVariant = Color(0xFFE0E0E0);  

  static const textPrimary    = Color(0xFFFFFFFF);  
  static const textSecondary  = Color(0xFF8A8A8A);  
  static const textHint       = Color(0xFF4A4A4A);  

  static const success        = Color(0xFFFFFFFF);  
  static const error          = Color(0xFFFF4444);  

  // === LIGHT MODE ===
  static const backgroundLight     = Color(0xFFFAFAFA);
  static const surfaceLight        = Color(0xFFFFFFFF);
  static const surfaceVariantLight = Color(0xFFF0F0F0);
  static const borderLight         = Color(0xFFE0E0E0);

  static const textPrimaryLight    = Color(0xFF0A0A0A);
  static const textSecondaryLight  = Color(0xFF6A6A6A);
  static const textHintLight       = Color(0xFFAAAAAA);
}

class AppStrings {
  static const appName = 'FitLife';
}

class AppDimensions {
  static const radiusSmall  = 8.0;
  static const radiusMedium = 16.0;
  static const radiusLarge  = 24.0;
  static const paddingPage  = 20.0;
}