import 'package:flutter/material.dart';

// App Constants
class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://127.0.0.1:8000'; // For Web browser and iOS simulator
  // static const String baseUrl = 'http://10.0.2.2:8000'; // For Android emulator
  
  static const String apiVersion = '/api';
  
  // Endpoints
  static const String loginEndpoint = '$apiVersion/token/';
  static const String refreshEndpoint = '$apiVersion/token/refresh/';
  static const String registerEndpoint = '$apiVersion/auth/register/';
  static const String profileEndpoint = '$apiVersion/auth/me/';
  static const String habitsEndpoint = '$apiVersion/habits/';
  static const String reflectionsEndpoint = '$apiVersion/journal/reflections/';
  static const String userStatsEndpoint = '$apiVersion/auth/stats/';
  
  // Storage Keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String usernameKey = 'username';
  
  // App Settings
  static const String appName = '7Habits+';
  static const String appVersion = '1.0.0';
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 12.0;
  static const double cardElevation = 4.0;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
}

// App Colors
class AppColors {
  // Primary Colors
  static const Color primaryColor = Color(0xFF4A90E2);
  static const Color secondaryColor = Color(0xFF50C878);
  static const Color accentColor = Color(0xFFFFD700);
  
  // Habit Colors (matching backend)
  static const Color habit1Color = Color(0xFFFF6B6B); // Be Proactive
  static const Color habit2Color = Color(0xFF4ECDC4); // Begin with End in Mind
  static const Color habit3Color = Color(0xFF45B7D1); // Put First Things First
  static const Color habit4Color = Color(0xFF96CEB4); // Think Win-Win
  static const Color habit5Color = Color(0xFFFFEAA7); // Seek First to Understand
  static const Color habit6Color = Color(0xFFDDA0DD); // Synergize
  static const Color habit7Color = Color(0xFFFFB6C1); // Sharpen the Saw
  
  // UI Colors
  static const Color backgroundColor = Color(0xFFF8F9FA);
  static const Color cardColor = Colors.white;
  static const Color shadowColor = Color(0x1A000000);
  
  // Text Colors
  static const Color primaryTextColor = Color(0xFF2C3E50);
  static const Color secondaryTextColor = Color(0xFF7F8C8D);
  static const Color mutedTextColor = Color(0xFFBDC3C7);
  
  // Status Colors
  static const Color successColor = Color(0xFF2ECC71);
  static const Color warningColor = Color(0xFFF39C12);
  static const Color errorColor = Color(0xFFE74C3C);
  static const Color infoColor = Color(0xFF3498DB);
  
  // Mood Colors
  static const Color mood1Color = Color(0xFFE74C3C); // Very Poor
  static const Color mood2Color = Color(0xFFF39C12); // Poor
  static const Color mood3Color = Color(0xFFFFD700); // Neutral
  static const Color mood4Color = Color(0xFF2ECC71); // Good
  static const Color mood5Color = Color(0xFF27AE60); // Excellent
  
  // Level Colors
  static const Color level1Color = Color(0xFFBDC3C7); // Beginner
  static const Color level2Color = Color(0xFF3498DB); // Developing
  static const Color level3Color = Color(0xFFF39C12); // Practicing
  static const Color level4Color = Color(0xFFE67E22); // Advanced
  static const Color level5Color = Color(0xFFE74C3C); // Master
  
  // Utility function to get habit color by order
  static Color getHabitColor(int order) {
    switch (order) {
      case 1: return habit1Color;
      case 2: return habit2Color;
      case 3: return habit3Color;
      case 4: return habit4Color;
      case 5: return habit5Color;
      case 6: return habit6Color;
      case 7: return habit7Color;
      default: return primaryColor;
    }
  }
  
  // Utility function to get mood color
  static Color getMoodColor(int mood) {
    switch (mood) {
      case 1: return mood1Color;
      case 2: return mood2Color;
      case 3: return mood3Color;
      case 4: return mood4Color;
      case 5: return mood5Color;
      default: return mood3Color;
    }
  }
  
  // Utility function to get level color
  static Color getLevelColor(int level) {
    switch (level) {
      case 1: return level1Color;
      case 2: return level2Color;
      case 3: return level3Color;
      case 4: return level4Color;
      case 5: return level5Color;
      default: return level1Color;
    }
  }
}

// App Text Styles
class AppTextStyles {
  // Headings
  static const TextStyle h1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.primaryTextColor,
  );
  
  static const TextStyle h2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.primaryTextColor,
  );
  
  static const TextStyle h3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.primaryTextColor,
  );
  
  static const TextStyle h4 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.primaryTextColor,
  );
  
  // Body text
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    color: AppColors.primaryTextColor,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    color: AppColors.primaryTextColor,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    color: AppColors.secondaryTextColor,
  );
  
  // Special styles
  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
  
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: AppColors.mutedTextColor,
  );
  
  static const TextStyle quote = TextStyle(
    fontSize: 16,
    fontStyle: FontStyle.italic,
    color: AppColors.secondaryTextColor,
  );
}
