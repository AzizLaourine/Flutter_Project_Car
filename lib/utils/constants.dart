import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'CarCare Pro';
  static const String appVersion = '1.0.0';

  // Collection names
  static const String usersCollection = 'users';
  static const String vehiclesCollection = 'vehicles';
  static const String interventionsCollection = 'interventions';

  // Storage paths
  static const String vehicleImagesPath = 'vehicles';
  static const String interventionImagesPath = 'interventions';

  // Notification channel
  static const String notificationChannelId = 'maintenance_channel';
  static const String notificationChannelName = 'Maintenance Reminders';
  static const String notificationChannelDescription =
      'Notifications for vehicle maintenance reminders';

  // Date formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String timeFormat = 'HH:mm';

  // Validation
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
}

class AppColors {
  static const Color primary = Color(0xFF0A84FF);
  static const Color secondary = Color(0xFF5AC8FA);
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFF9500);
  static const Color danger = Color(0xFFFF453A);
  static const Color surface = Color(0xFF1C1C1E);
  static const Color background = Color(0xFF000000);
  static const Color cardBackground = Color(0xFF1C1C1E);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color textTertiary = Color(0xFF636366);
}
