import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'constants.dart';

class AppHelpers {
  // Date formatting
  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }
  
  static String formatDateDisplay(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }
  
  static String formatDateRelative(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return formatDateDisplay(date);
    }
  }
  
  // Time formatting
  static String formatTime(DateTime time) {
    return DateFormat('HH:mm').format(time);
  }
  
  // Toast messages
  static void showToast(String message, {bool isError = false}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: isError ? AppColors.errorColor : AppColors.successColor,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }
  
  static void showSuccess(String message) {
    showToast(message, isError: false);
  }
  
  static void showError(String message) {
    showToast(message, isError: true);
  }
  
  // Validation helpers
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
  
  static bool isValidPassword(String password) {
    return password.length >= 6;
  }
  
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!isValidEmail(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }
  
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (!isValidPassword(value)) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }
  
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }
  
  // Number formatting
  static String formatNumber(int number) {
    return NumberFormat('#,###').format(number);
  }
  
  // Mood helpers
  static String getMoodEmoji(int mood) {
    switch (mood) {
      case 1: return '😞';
      case 2: return '😕';
      case 3: return '😐';
      case 4: return '😊';
      case 5: return '😄';
      default: return '😐';
    }
  }
  
  static String getMoodText(int mood) {
    switch (mood) {
      case 1: return 'Very Poor';
      case 2: return 'Poor';
      case 3: return 'Neutral';
      case 4: return 'Good';
      case 5: return 'Excellent';
      default: return 'Neutral';
    }
  }
  
  // Level helpers
  static String getLevelText(int level) {
    switch (level) {
      case 1: return 'Beginner';
      case 2: return 'Developing';
      case 3: return 'Practicing';
      case 4: return 'Advanced';
      case 5: return 'Master';
      default: return 'Beginner';
    }
  }
  
  static IconData getLevelIcon(int level) {
    switch (level) {
      case 1: return Icons.brightness_1;
      case 2: return Icons.brightness_2;
      case 3: return Icons.brightness_3;
      case 4: return Icons.brightness_4;
      case 5: return Icons.brightness_5;
      default: return Icons.brightness_1;
    }
  }
  
  // Habit helpers
  static IconData getHabitIcon(String iconName) {
    switch (iconName) {
      case 'person': return Icons.person;
      case 'target': return Icons.track_changes;
      case 'calendar': return Icons.calendar_today;
      case 'handshake': return Icons.handshake;
      case 'ear': return Icons.hearing;
      case 'users': return Icons.group;
      case 'refresh': return Icons.refresh;
      default: return Icons.circle;
    }
  }
  
  // Debug helpers
  static void debugPrint(String message) {
    if (true) { // Change to false in production
      print('[7Habits+] $message');
    }
  }
  
  // Navigation helpers
  static void navigateToPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }
  
  static void navigateAndReplace(BuildContext context, Widget page) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }
  
  static void navigateAndClearStack(BuildContext context, Widget page) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => page),
      (route) => false,
    );
  }
}
